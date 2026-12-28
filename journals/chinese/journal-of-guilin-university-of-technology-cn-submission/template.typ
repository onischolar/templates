#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let present(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let geo=(width:210mm,height:286mm,margin:(left:25mm,right:25mm,top:20mm,bottom:20mm),numbering:"1",number-align:bottom+center)
  set page(..geo,header:context{
    let n=counter(page).get().first()
    if n>1{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt)
      let short=if present(val("running_title")){val("running_title")}else{meta.title}
      let author=if authors.len()==0{[]}
        else if authors.len()==1{authors.first().name}
        else{[#authors.first().name 等]}
      align(right,[#author#if present(author){h(1em)}#short])
      line(length:100%,stroke:.35pt)
    }
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  let row(body,face:zh-serif,fs:9pt,weight:"regular",where:left,gap:3pt,sticky:false,line-height:17pt)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:calc.max(line-height - fs,1.5pt),spacing:calc.max(line-height - fs,1.5pt),justify:where==left)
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
    row(meta.title,face:zh-strong,fs:22pt,weight:"bold",where:center,gap:5pt,sticky:true,line-height:32pt)
    if authors.len()>0{
      row(authors.map(a=>name(a)).join("　"),face:zh-kai,fs:12pt,where:center,sticky:true,line-height:21pt)
      if units.len()>0{row([（#orgs()）],where:left,gap:8pt)}
    }
    if present(sect("abstract")){row([#strong[摘　要：]#sect("abstract")])}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
    let codes=()
    for (k,l) in (("clc","中图分类号："),("document_code","文献标志码：")){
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
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 and intro and n.first()==1{[0]}
    else if n.len()>0{(n.first() - (if intro{1}else{0}),..n.slice(1)).map(str).join(".")}
  })
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  
  show heading.where(level:1):set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  show heading.where(level:1):set block(above:5pt,below:5pt,sticky:true)
  show heading.where(level:2):set block(above:5pt,below:5pt,sticky:true)
  let inline-h(it)=context{
    let n=if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    [#h(-21pt)#text(font:zh-kai,size:10.5pt,weight:"regular")[#n#h(1em)#it.body]#h(2em)]
  }
  show heading.where(level:3):it=>inline-h(it)
  show heading.where(level:4):it=>inline-h(it)
  show heading.where(level:5):it=>inline-h(it)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set figure(numbering:"1")
  show figure:set block(above:4pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.where(kind:table):it=>{
    show figure.caption:set text(font:zh-strong,size:9pt)
    it
  }
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  context{
    front()
    if notes.len()>0{
      let h=measure(note-block(),width:160mm).height
      if h < 70mm{place(bottom,float:true,clearance:5pt,note-block())}
      else{note-block()}
    }
    if present(body){oni-run-in-headings(body,levels:(3,4,5))}
    let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
      counter(heading).update(0)
      set heading(supplement: lab, numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      show heading.where(level: 1): h => if heading-style == none { h } else { context {
        let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
        heading-style(if n == [] { h.body } else { [#n #h.body] })
      }}
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
        flow(content)
      }
      if cuts.len() == 0 {
        heading(numbering: none)[#lab A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
    }
    if present(sect("appendix")){
      render-appendix(sect("appendix"),flow:x=>oni-run-in-headings(x,levels:(3,4,5)))
    }
    if not meta.is_blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
    if present(sect("bibliography")){
      row([参考文献],face:zh-strong,fs:12pt,weight:"regular",sticky:true)
      set par(justify:false)
      render-bib(sect("bibliography"),size:9pt,leading:1.8pt,entry-spacing:1.8pt)
    }
    if present(val("title_en")) or present(sect("abstract-en")) or meta.keywords_en_list.len()>0{
      if present(val("title_en")){
        row(val("title_en"),face:latin-serif,fs:16pt,weight:"bold",where:center,gap:10.5pt,sticky:true)
        if authors.len()>0{
          row(authors.map(a=>name(a,en:true)).join("　"),face:latin-serif,fs:12pt,where:center)
          let u=orgs(en:true)
          if present(u){row([( #u )],face:latin-serif,fs:10.5pt,where:center,gap:10.5pt,line-height:12.6pt)}
        }
      }
      if present(sect("abstract-en")){row([#strong[Abstract: ]#sect("abstract-en")],face:latin-serif,fs:10.5pt,line-height:12.6pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,fs:10.5pt,line-height:12.6pt)}
    }

  }
}
