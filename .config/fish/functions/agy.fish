# agy hardcodes ~/.gemini and ignores XDG_CONFIG_HOME; --gemini_dir is the only
# flag that relocates settings.json and state together (see agents/contexts/harnesses.md).
function agy --wraps agy --description 'Antigravity CLI with XDG gemini_dir'
    if string match -q -- '--gemini_dir*' $argv
        command agy $argv
    else
        set -l cfg (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo $HOME/.config)
        command agy --gemini_dir="$cfg/gemini" $argv
    end
end
