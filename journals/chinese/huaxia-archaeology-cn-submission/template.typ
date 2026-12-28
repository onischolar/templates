#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  // Source titles and captions are Chinese. The English abstract is independent.
  show: oni-figures.with(layout:p=>{
    let caption=block(width:100%,sticky:p.above,align(center,p.caption))
    let body=if p.kind==image {align(center,p.body)}else{p.body}
    if p.above {
      p.words
      caption
      body
    }else{
      body
      caption
    }
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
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
  let note-label(n)=label("hxkg-endnote-"+str(n))
  let reference-marker(n)=[\[#n\]]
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
  row([#meta.title#if named and has(param("funding")) {super("*")}],size:18pt,weight:"bold",where:center,below:10pt)
  if authors.len()>0 {row(authors.map(person).join("　"),size:13pt,font:zh-kai,where:center)}
  if units.len()>0 {row([（#unit-list）],size:10.5pt,where:center,below:6pt)}
  if named and has(param("funding")) {
    let funding=block(width:100%,{
      line(length:35%,stroke:0.5pt)
      row([\* #param("funding")],size:9pt)
    })
    context {
      if measure(funding,width:160mm).height < 180pt {place(bottom,float:true,clearance:6pt,funding)}else{funding}
    }
  }
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(get("abstract")) {row([#strong[摘 要：]#get("abstract")])}
  {
    set text(font:latin-serif,lang:"en")
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    if has(get("abstract-en")) {row([#strong[Abstract:] #get("abstract-en")],font:latin-serif,below:6pt)}
  }
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set block(sticky:true,above:8pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"一")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"一")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  get("body")
  if named and has(param("field_team")) {row([#strong[附记：]#param("field_team")],above:6pt)}
  if named and has(param("writing_team")) {row([#strong[执笔：]#param("writing_team")])}
  if named and has(get("acknowledgements")) {row([#strong[附记：]#get("acknowledgements")])}
  if has(get("appendix")) {
    {
      let ap-content=get("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }
  }
  if named and has(param("author_bio")) {row([#strong[作者简介：]#param("author_bio")])}
  if named and has(param("correspondence")) {row([#strong[通信信息：]#param("correspondence")])}
  context {
    let notes=query(footnote)
    if notes.len()>0 {
      v(7pt)
      line(length:35%,stroke:0.5pt)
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
}
