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
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  // Continuous endnotes, shared by source citations and explanatory notes.
  let note-label(n)=label("mq-fiction-endnote-"+str(n))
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
  let funds=if named{param("funding")}else{""}
  let fund-line()=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    line(length:33%,stroke:.4pt)
    [#"*" #funds]
  })
  context { if has(funds) and measure(fund-line(),width:160mm).height < 40mm {place(bottom,float:true,clearance:6pt,fund-line())} }
  row([#meta.title#if has(funds){super("*")}],size:16pt,weight:"regular",where:center,below:10pt)
  if named and authors.len()>0{row(authors.map(a=>a.name).join("　"),size:12pt,where:center,below:8pt)}
  if has(get("abstract")) {
    row([#h(2em)#text(font:zh-strong,weight:"bold")[内容提要]#h(1em)#get("abstract")],size:10.5pt,font:zh-kai,below:4pt)
  }
  if meta.keywords_list.len()>0 {
    row([#h(2em)#text(font:zh-strong,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join("　")],size:10.5pt,font:zh-kai,below:6pt)
  }
  if has(param("doi")){row([DOI:#param("doi")],font:latin-serif,size:10.5pt,below:4pt)}
  context { if has(funds) and measure(fund-line(),width:160mm).height >= 40mm {fund-line()} }
  show quote.where(block:true): it=>block(width:100%,above:10.5pt,below:10.5pt,inset:(left:21pt,right:21pt),{
    set text(font:zh-kai,size:10.5pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    it.body
  })
  set heading(numbering:none,supplement:[节])
  show heading:set block(sticky:true,above:10.5pt,below:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set align(center)
  show heading.where(level:3):set text(size:10.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:5pt)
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
      row([注释],size:10.5pt,weight:"bold",below:6pt)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:9pt)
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
  if named {
    if units.len()>0{row([#strong[单位：]#unit-list],below:4pt)}
    let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if en.len()>0{row(en.join(", "),font:latin-serif,below:4pt)}
    if has(param("author_bio")){row([#strong[作者简介：]#param("author_bio")],below:4pt)}
    if has(param("correspondence")){row([#strong[通信信息：]#param("correspondence")],below:4pt)}
    if has(param("contact")){row([#strong[联系方式：]#param("contact")],below:4pt)}
  }

}
