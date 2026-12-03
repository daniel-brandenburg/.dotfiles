function clean-worktrees
    set -l main_branch main

    # Capture branches to delete once
    set -l branches_to_delete (
        git for-each-ref --format='%(refname:short)' refs/heads/ |
        while read -l branch
            if test "$branch" != "$main_branch"
                echo "$branch"
            end
        end
    )

    # Capture worktrees to delete once
    set -l worktrees_to_delete (
        git worktree list --porcelain |
        awk -v main_branch="$main_branch" '
            /^worktree / {
                path=$0
                sub(/^worktree /, "", path)
            }
            /^branch / {
                branch=$0
                sub(/^branch refs\/heads\//, "", branch)

                if (branch != main_branch) {
                    print path
                }
            }
        '
    )

    echo "The following local branches will be deleted:"
    if test (count $branches_to_delete) -eq 0
        echo "  (none)"
    else
        for branch in $branches_to_delete
            echo "  $branch"
        end
    end

    echo
    echo "The following worktrees will be removed:"
    if test (count $worktrees_to_delete) -eq 0
        echo "  (none)"
    else
        for worktree in $worktrees_to_delete
            echo "  $worktree"
        end
    end

    echo
    read -P "Delete everything listed above? [y/N] " confirm

    if test "$confirm" != y -a "$confirm" != Y
        echo "Aborted."
        return 0
    end

    echo
    echo "Removing worktrees..."

    for worktree in $worktrees_to_delete
        echo "  Removing: $worktree"
        git worktree remove --force "$worktree"
    end

    echo
    echo "Deleting branches..."

    for branch in $branches_to_delete
        echo "  Deleting: $branch"
        git branch -D "$branch"
    end

    git worktree prune

    echo
    echo "✓ Cleanup complete. '$main_branch' was preserved."
end
