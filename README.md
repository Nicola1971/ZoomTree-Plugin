# ZoomTree-Plugin 1.4.0 for Evolution cms 1.4.x 1.3.x


Been building with Evolution CMS since the days of MODX Evo 0.9? Squinting at the resource tree like it's the fine print on a contract? You're not alone, and you don't need new glasses. You need ZoomTree.
Zoom Tree plugin adds a small input range to zoom resource tree

**more info and instructions**: https://www.tattoocms.it/extras/plugins/zoomtree.html

![zoomtreee](https://user-images.githubusercontent.com/7342798/33218965-05130402-d140-11e7-8e9a-8a3a7c88e888.jpg)


# Troubleshooting

#### Q: Cant see the range input in Elements in Tree tabs

R: 
- Go to **Elements > Plugins > Edit Plugin Execution Order > OnManagerTreePrerender** 
- Drag **ZoomTree** Plugin ABOVE **Elements in Tree**
- Save

