# Beast Evolution discovery artwork

Open [the review gallery](index.html) for all six images or [the size comparison](preview.jpg) to see the icons at 50 px and the thumbnails at 306 x 172 px. Clicking any image in the gallery opens the individual export.

## Visual direction

On December 6, 2026, the public Computer / All Locations view of Roblox Charts showed rows of roughly 150 px square images. The green foreground monkey in *untitled monkey game* separated clearly from its smaller gold pursuer. The alien's eyes and hands above a wall in *Road to Area 51* made its pose readable at a glance. The red car and its title competed for the square in *Crash Engine*. This led to three text-free icons with different focal points: Mouse's face, a shared gesture, and Wolf's profile. [Roblox Charts](https://www.roblox.com/charts)

Strongman Simulator's public game page displayed a wide carousel beside the title and Play button. In its barbell art the plates, hands and face communicated training in a single glance. For Beast Evolution, one thumbnail puts the viewer at treadmill height. Another uses both ends of a lifted bar to frame Gorilla. The third uses the difference in height between Mouse and Gorilla to give the carousel a quieter moment. [Strongman Simulator](https://www.roblox.com/games/6766156863)

The prior [17-experience art study](../../../docs/Research/Visual%20Market%20Research.md) informed the choice of subjects. The personalized Roblox Home feed required sign-in and Beast Evolution's public game page displayed “Content not accessible” to a signed-out visitor. The observations above come from public Charts and the Strongman game page.

## Files

- `icons/` contains the three 512 x 512 PNG exports.
- `thumbnails/` contains the three 1920 x 1080 JPEG exports for Roblox Home and the experience detail page.
- `masters/` holds the original high-resolution raster illustrations. Project-owned render references are under `assets/renders/`.
- [Briefs](briefs.json) records each production prompt and its render references. [Manifest](manifest.json) lists dimensions, sizes and alt text.
- Running `py assets/branding/discovery/export.py` from the repository root rebuilds exports and previews from the masters on Windows with Pillow and Arial Bold installed.

The built-in image generator used the project's rendered rigs as visual references. Poses, lighting and backgrounds are illustrations. All six assets are prepared for owner review. [Roblox icon specifications](https://create.roblox.com/docs/production/publishing/experience-icons) · [Roblox thumbnail specifications](https://create.roblox.com/docs/production/publishing/thumbnails)
