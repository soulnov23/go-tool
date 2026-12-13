package main

import (
	_ "embed"
	"encoding/json"
	"fmt"
	"log"
	"os"
	"path/filepath"
)

var (
	goVersion       string
	gitBranch       string
	gitCommitID     string
	gitCommitTime   string
	gitCommitAuthor string
)

//go:embed .clangd
var clangdConfig []byte

var drivers = map[string]string{
	".c":   "/usr/bin/clang",
	".cc":  "/usr/bin/clang++",
	".cpp": "/usr/bin/clang++",
	".cxx": "/usr/bin/clang++",
}

type compileCommand struct {
	Directory string   `json:"directory"`
	Arguments []string `json:"arguments"`
	File      string   `json:"file"`
}

func main() {
	// 不使用flag解析，避免任意参数被flag拒绝，只单独识别-version
	if len(os.Args) == 2 && (os.Args[1] == "-version" || os.Args[1] == "--version") {
		fmt.Printf("go version: %s\n", goVersion)
		fmt.Printf("git branch: %s\n", gitBranch)
		fmt.Printf("git commit id: %s\n", gitCommitID)
		fmt.Printf("git commit time: %s\n", gitCommitTime)
		fmt.Printf("git commit author: %s\n", gitCommitAuthor)
		return
	}

	log.SetFlags(0)
	log.SetPrefix("\033[1;32m[clangdinit]\033[m ")

	// 获取当前工作目录
	cwd, err := os.Getwd()
	if err != nil {
		log.Fatalf("❌ 获取当前工作目录失败: %v", err)
	}

	// 刷新compile_commands.json
	if err := refreshCompileCommands(cwd); err != nil {
		log.Fatalf("❌ 刷新compile_commands.json失败: %v", err)
	}

	// 刷新.clangd
	if len(os.Args) <= 1 {
		if err := refreshClangdConfig(cwd); err != nil {
			log.Fatalf("❌ 刷新.clangd失败: %v", err)
		}
	}
}

// 扫描源文件并刷新compile_commands.json
func refreshCompileCommands(root string) error {
	var sources []string
	if err := filepath.WalkDir(root, func(path string, d os.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() {
			return nil
		}
		ext := filepath.Ext(path)
		if _, ok := drivers[ext]; !ok {
			return nil
		}
		rel, err := filepath.Rel(root, path)
		if err != nil {
			return err
		}
		sources = append(sources, rel)
		return nil
	}); err != nil {
		return err
	}
	if len(sources) == 0 {
		log.Print("📢 未扫描到源文件，跳过刷新compile_commands.json")
		return nil
	}

	commands := make([]compileCommand, 0, len(sources))
	for _, src := range sources {
		ext := filepath.Ext(src)
		commands = append(commands, compileCommand{
			Directory: root,
			Arguments: []string{drivers[ext], "-c", src},
			File:      filepath.Join(root, src),
		})
	}

	payload, err := json.MarshalIndent(commands, "", "    ")
	if err != nil {
		return err
	}

	output := filepath.Join(root, "compile_commands.json")
	if err := os.WriteFile(output, payload, 0o644); err != nil {
		return err
	}
	log.Printf("✅ 已刷新compile_commands.json[%d个源文件]", len(sources))
	return nil
}

// 刷新.clangd
func refreshClangdConfig(root string) error {
	output := filepath.Join(root, ".clangd")
	if err := os.WriteFile(output, clangdConfig, 0o644); err != nil {
		return err
	}
	log.Print("✅ 已刷新.clangd")
	return nil
}
