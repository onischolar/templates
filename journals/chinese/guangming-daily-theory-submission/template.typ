#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:26mm,right:26mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:8pt,gap:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let front(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  if has(m("column")){front([【#m("column")】],face:zh-strong,size:11pt,sticky:true)}
  front(meta.title,face:zh-serif,size:22pt,weight:"bold",pos:center,below:10pt,sticky:true)
  if has(m("subtitle")){front(m("subtitle"),size:15pt,weight:"bold",pos:center,sticky:true)}
  if authors.len()>0{front(authors.map(a=>a.name).join("　"),face:zh-kai,size:14pt,pos:center,below:13pt,sticky:true)}
  set heading(numbering:none)
  show heading:set text(font:zh-strong,size:13pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if has(s("notes")){s("notes")}
  if signed{
    if has(m("author_bio")){front([（作者系#m("author_bio")）],face:zh-kai,size:11pt,pos:right)}
    else if authors.len()>0{
      let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
      if units.len()>0{front([（作者单位：#units.join("；")）],face:zh-kai,size:11pt,pos:right)}
    }
    if has(m("funding")){front([基金项目：#m("funding")],size:10.5pt)}
    if has(m("contact")){front([联系方式：#m("contact")],size:10.5pt)}
    if has(s("acknowledgements")){front([致谢：#s("acknowledgements")],size:10.5pt)}
  }
  let manual=s("bib_manual")
  if has(manual) or has(s("bibliography")){
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),leading:5pt,entry-spacing:5pt)
  }
}
