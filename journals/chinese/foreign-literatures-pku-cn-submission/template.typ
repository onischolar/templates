#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  let param(k)=meta.at(k,default:"")
  let get(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(x=>x.name).filter(has).dedup()
  let person(a)={
    let ix=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#a.name#if units.len()>1 and ix.len()>0 {super(ix.join(","))}]
  }
  let unit-list=units.enumerate().map(((i,u))=>[#if units.len()>1 {[(#(i+1)) ]}#u]).join("；")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  // Continuous endnotes, shared by source citations and explanatory notes.
  let note-label(n)=label("pku-fl-endnote-"+str(n))
  let reference-marker(n)=numbering("①",n)
  let bibliography-targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in bibliography-targets {it.body}else{it}
  set footnote(numbering:reference-marker)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),reference-marker(n)))
  }
  let row(content,size:11pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,content)
  })
  row(meta.title,size:18pt,weight:"bold",where:center,below:10pt)
  if has(get("abstract")) {
    row([#h(2em)#text(font:zh-strong,weight:"bold")[内容提要]#h(1em)#get("abstract")],size:10.5pt,font:zh-kai,below:4pt)
  }
  if meta.keywords_list.len()>0 {
    row([#h(2em)#text(font:zh-strong,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("　")],size:10.5pt,font:zh-kai,below:6pt)
  }
  show quote.where(block:true): it=>block(width:100%,above:19pt,below:19pt,inset:(left:21pt),{
    set text(font:zh-fangsong,size:10.5pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    it.body
  })
  set heading(numbering:none,supplement:[节])
  show heading:set block(sticky:true,above:19pt,below:19pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
  show heading:set text(font:zh-strong,size:14pt,weight:"bold")
  show heading:set align(center)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:(x:3pt,top:3pt,bottom:6pt))
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  get("body")
  if has(get("appendix")) {
    heading(numbering:none)[附录]
    get("appendix")
  }
  if named and has(get("acknowledgements")){row([致谢：#get("acknowledgements")])}
  context {
    let notes=query(footnote)
    if notes.len()>0 {
      v(7pt)
      row([注释],size:12pt,weight:"bold",below:6pt)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
          [#reference-marker(n)#note-label(n) #f.body]
        })
      }
    }
    let manual=slots.at("bib_manual",default:none)
    if manual!=none {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
      manual
    }
  }
  if has(param("title_en")){row(param("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,above:8pt,below:6pt)}
  if has(get("abstract-en")){row([#strong[Abstract]#h(1em)#get("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords]#h(1em)#meta.keywords_en_list.join("　")],font:latin-serif,size:10.5pt)}
  if named {
    if authors.len()>0{row([#strong[作者：]#authors.map(person).join("　")],above:7pt,below:4pt)}
    if units.len()>0{row([#strong[单位：]#unit-list],below:4pt)}
    let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if en.len()>0{row(en.join(", "),font:latin-serif,below:4pt)}
    if has(param("author_bio")){row([#strong[作者简介：]#param("author_bio")],below:4pt)}
    if has(param("funding")){row([#strong[基金项目：]#param("funding")],below:4pt)}
    if has(param("correspondence")){row([#strong[通信信息：]#param("correspondence")],below:4pt)}
  }

}
