#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let p(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let note-label(n)=label("rmyy-endnote-"+str(n))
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
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,below:12pt)
  if authors.len()>0 {row([■ #authors.map(a=>a.name).join("　")],size:12pt,where:center,below:12pt)}
  set heading(numbering:(..args)=>{
    let nums=args.pos()
    if nums.len()==1 {numbering("一、",nums.last())}
    else if nums.len()==2 {numbering("（一）",nums.last())}
    else if nums.len()==3 {numbering("1.",nums.last())}
    else {numbering("（1）",nums.last())}
  },supplement:[节])
  show heading:set block(sticky:true,above:8pt,below:7pt)
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:14pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  slot("body")
  if signed and has(slot("acknowledgements")) {row(slot("acknowledgements"),above:6pt)}
  if has(slot("appendix")) {
    {
      let ap-content=slot("appendix")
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
  context {
    let notes=query(footnote)
    if notes.len()>0 {
      v(7pt)
      line(length:35%,stroke:0.5pt)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
          [#reference-marker(n)#note-label(n) #f.body]
        })
      }
    }
    let manual=slots.at("bib_manual",default:none)
    if manual!=none {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
      manual
    }
  }
  if signed and has(p("funding")) {row([［#p("funding")］],size:10.5pt,above:6pt)}
  if signed {
    for a in authors {
      let affiliation=a.affiliation_list.map(u=>u.name).filter(has).dedup().join("；")
      if has(affiliation) {row([#a.name　#affiliation],size:10.5pt)}
    }
    if has(p("author_bio")) {row(p("author_bio"),size:10.5pt)}
    if has(p("correspondence")) {row([#strong[联系方式：]#p("correspondence")],size:10.5pt)}
  }
}
