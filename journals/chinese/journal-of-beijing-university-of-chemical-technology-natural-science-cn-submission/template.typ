#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let present(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let geo=(paper:"a4",margin:(left:20mm,right:20mm,top:30mm,bottom:30mm),numbering:"1",number-align:bottom+center)
  set page(..geo,columns:2)
  set columns(gutter:6mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  let row(body,face:zh-serif,fs:9pt,weight:"regular",where:left,gap:3pt,sticky:false)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.2,spacing:fs*.2,justify:where==left)
    align(where,body)
  })
  let name(a,en:false)={
    let n=a.at("name_en",default:"")
    if en and present(n){n}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if ids.len()>0 and units.len()>1{super(ids.map(n=>str(units.position(u=>u==n)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }
  let orgs(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let e=raw.find(u=>u.name==n and present(u.at("name_en",default:"")))
      let v=if en{if e!=none{e.name_en}}else{n}
      if present(v){out.push(if units.len()>1{[#(i+1). #v]}else{v})}
    }
    out.join(if en{"; "}else{"；"})
  }
  let front()={
    if not meta.is_blind and present(val("article_citation")){row([#strong[引用格式：]#val("article_citation")],gap:5pt)}
    row(meta.title,face:zh-strong,fs:22pt,weight:"bold",where:center,gap:10.5pt,sticky:true)
    if authors.len()>0{
      row(authors.map(a=>name(a)).join("　"),face:zh-fangsong,fs:10.5pt,where:center,sticky:true)
      if units.len()>0{row([（#orgs()）],where:center,gap:10.5pt)}
    }
    if present(sect("abstract")){row([#strong[摘　要：]#sect("abstract")])}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
    let codes=()
    for (k,l) in (("clc","中图分类号："),("doi","DOI: ")){
      if present(val(k)){codes.push([#strong(l)#text(font:latin-serif,val(k))])}
    }
    if codes.len()>0{row(codes.join(h(1.5em)))}
  }
  let notes=()
  if not meta.is_blind{
    for (k,l) in (("received_date","收稿日期："),("funding","基金项目："),("author_bio","第一作者："),("corresponding_info","通信联系人："),("contact_address","E-mail：")){
      if present(val(k)){notes.push([#l#val(k)])}
    }
  }
  let note-block()=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    line(length:55%,stroke:.5pt)
    for n in notes{n;parbreak()}
  })
  let body=sect("body")
  let first=if present(body){body.at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let intro=first!=none and first.body in ([引言],[前言])
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 and intro and n.first()==1{[]}
    else if n.len()>0{(n.first() - (if intro{1}else{0}),..n.slice(1)).map(str).join(".")}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-fangsong,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show heading:set block(above:3pt,below:3pt,sticky:true)
  show heading:set align(left)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set figure(numbering:"1")
  show figure:set block(above:4pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  context{
    if not present(body){
      set page(..geo,columns:1)
      front()
      if notes.len()>0{place(bottom,float:true,clearance:5pt,note-block())}
    }else{
      let front-h=measure(block(width:100%,front()),width:170mm).height
      let note-h=if notes.len()>0{measure(note-block(),width:82mm).height}else{0pt}
      if front-h+note-h+40pt>237mm{
        set page(..geo,columns:1)
        front()
        if notes.len()>0{place(bottom,float:true,clearance:5pt,note-block())}
        set page(..geo,columns:2)
      }else{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,front()))
        if notes.len()>0{place(bottom,float:true,clearance:5pt,note-block())}
      }
      body
    }
    if present(sect("appendix")){render-appendix(sect("appendix"))}
    if not meta.is_blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
    if present(sect("bibliography")){
      row([参考文献：],face:zh-strong,weight:"bold",sticky:true)
      set par(justify:false)
      render-bib(sect("bibliography"),size:9pt,leading:1.8pt,entry-spacing:1.8pt)
    }
    if present(val("title_en")) or present(sect("abstract-en")) or meta.keywords_en_list.len()>0{
      set page(..geo,columns:1)
      if present(val("title_en")){
        row(val("title_en"),face:latin-serif,fs:16pt,weight:"bold",where:center,gap:10.5pt,sticky:true)
        if authors.len()>0{
          row(authors.map(a=>name(a,en:true)).join("　"),face:latin-serif,fs:12pt,where:center)
          let u=orgs(en:true)
          if present(u){row([( #u )],face:latin-serif,where:center,gap:10.5pt)}
        }
      }
      if present(sect("abstract-en")){row([#strong[Abstract: ]#sect("abstract-en")],face:latin-serif,fs:10.5pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,fs:10.5pt)}
    }
  }
}
