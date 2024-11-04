package utils

import (
    "os"
    "path/filepath"
    "strings"
)

// FindYAMLFiles recursively finds all YAML files in the specified directory.
func FindYAMLFiles(dir string) ([]string, error) {
    var yamlFiles []string

    // Walk through the directory and find all .yaml or .yml files
    err := filepath.Walk(dir, func(path string, info os.FileInfo, err error) error {
        if err != nil {
            return err
        }

        // Check if the file has a .yaml or .yml extension
        if !info.IsDir() && (strings.HasSuffix(info.Name(), ".yaml") || strings.HasSuffix(info.Name(), ".yml")) {
            yamlFiles = append(yamlFiles, path)
        }
        return nil
    })

    if err != nil {
        return nil, err
    }
    return yamlFiles, nil
}
