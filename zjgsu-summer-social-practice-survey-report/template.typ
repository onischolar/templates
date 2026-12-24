#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let blind=meta.is_blind==true
  let authors=if blind {()} else {meta.authors}
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let fs=latin-serif.slice(0,2)+zh-fangsong
  let content(k)=slots.at(k,default:[])
  let filled(x)=x!="" and x!=[] and x!=none
  let styled(font,size,body,bold:false)=text(font:font,size:size,weight:if bold {"bold"}else{"regular"},body)
  let nums(..xs)={
    let v=xs.pos()
    let x=v.last()
    if v.len()==1 {numbering("一、",x)}
    else if v.len()==2 {[（#numbering("一",x)）]}
    else if v.len()==3 {[#x.]}
    else {[（#x）]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,justify:true,first-line-indent:(amount:2em,all:true))
  block(width:100%,sticky:true,align(center,{
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
    styled(hei,18pt,meta.title,bold:true)
  }))
  if authors.len()>0 {
    let groups=(:)
    for a in authors {
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(filled).dedup()
      for unit in if units.len()>0 {units}else{("浙江工商大学",)} {
        groups.insert(unit,(groups.at(unit,default:())+(a.name,)).dedup())
      }
    }
    block(width:100%,sticky:true,align(center,{
      set par(leading:11.5pt,spacing:11.5pt,first-line-indent:0pt)
      for (unit,names) in groups.pairs() {
        styled(song,10.5pt,[#unit：#names.join("、")],bold:true)
        parbreak()
      }
    }))
  }

  let abst=content("abstract")
  let keys=meta.keywords_list
  if filled(abst) or keys.len()>0 {
    set text(font:fs,size:12pt)
    if filled(abst) {[#text(stroke:.17pt+black,strong[摘要：])#abst]}
    if keys.len()>0 {parbreak(); [#text(stroke:.17pt+black,strong[关键词：])#keys.join("；")]}
  }
  set heading(numbering:nums)
  show heading:it=>{
    let level=calc.min(it.level,4)
    let font=(hei,song,kai,fs).at(level - 1)
    let size=(16pt,15pt,14pt,12pt).at(level - 1)
    let prefix=if it.numbering!=none {counter(heading).display(it.numbering)}else{[]}
    block(width:100%,sticky:true,above:10pt,below:10pt,{
      set par(leading:22pt - size,spacing:22pt - size,first-line-indent:0pt)
      set text(overhang:false)
      // The configured Kai and Fangsong families may have only one installed face.
      let line=styled(font,size,prefix+it.body,bold:level!=1)
      pad(left:2*size,if level>=3 {text(stroke:.17pt+black,line)}else{line})
    })
  }
  show figure.caption: set text(font:song,size:10.5pt)
  show figure.caption: set par(leading:11.5pt,spacing:11.5pt,first-line-indent:0pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):it=>block(above:22pt,below:22pt,it)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table: set text(font:song,size:10.5pt)
  show table: set par(leading:11.5pt,spacing:11.5pt,first-line-indent:0pt)
  set footnote(numbering:n=>context {
    let notes=query(footnote)
    let ref=notes.at(n - 1,default:none)
    if ref==none {n} else {
      notes.slice(0,n).filter(f=>f.location().page()==ref.location().page()).len()
    }
  })
  slots.body
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    block(above:10pt,below:10pt,sticky:true,strong[参考文献：])
    render-bib(slots.bibliography)
  }
  if filled(content("appendix")) {
    heading(level:1,numbering:none,[附录])
    content("appendix")
  }
}
