#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.captions
      v(4pt)
      p.body
    }else{
      p.body
      p.captions
    }
    if p.note!=none{p.note}
    p.footnotes
  })
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  let author-line=authors.map(a=>{
    let indices=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#a.name#if units.len()>1 and indices.len()>0{super(indices.join(","))}]
  }).join(h(1em))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line-block(c,size:12pt,font:zh-serif,bold:false,a:left,space:6pt,sticky:false)=if filled(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  line-block(meta.title,font:zh-strong,size:18pt,bold:true,a:center,space:12pt,sticky:true)
  line-block(author-line,font:zh-serif,size:12pt,a:center,sticky:true)
  if units.len()>0{
    line-block(units.enumerate().map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#u]).join(linebreak()),size:10.5pt,a:center,sticky:true)
  }
  if filled(slot("abstract")){line-block([#strong[摘要：]#slot("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{line-block([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  if filled(field("title_en")){line-block(field("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)}
  if filled(slot("abstract-en")){line-block([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{line-block([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  set heading(numbering:none,supplement:[节])
  show heading:set block(sticky:true,above:9pt,below:6pt)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{
      link(it.target,it.element.body)
    }else{it}
  }
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:4pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  slot("body")
  if filled(slot("appendix")){heading[附录];slot("appendix")}
  if not meta.is_blind{
    if filled(slot("acknowledgements")){line-block([#strong[致谢：]#slot("acknowledgements")])}
    if filled(field("funding")){line-block([基金项目：#field("funding")],size:10.5pt)}
  }
  if filled(slot("bibliography")) or filled(slot("bib_manual")){
    line-block([参考文献],font:zh-strong,bold:true,sticky:true)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    render-bib(slots.bibliography)
  }
  if not meta.is_blind{
    if filled(field("author_bio")){line-block([作者简介：#field("author_bio")],size:10.5pt)}
    if filled(field("correspondence")){line-block([通信作者：#field("correspondence")],size:10.5pt)}
    if filled(field("contact_address")){line-block([通信地址：#field("contact_address")],size:10.5pt)}
    if filled(field("phone")){line-block([联系电话：#field("phone")],size:10.5pt)}
    if filled(field("email")){line-block([电子邮箱：#field("email")],size:10.5pt)}
  }
}
