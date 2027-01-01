#!/bin/bash
find -type f -mtime -7 -size +1M ! -name "*.gz"
