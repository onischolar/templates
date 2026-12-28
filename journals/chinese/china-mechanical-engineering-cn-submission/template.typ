#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[], "",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let display-name(a,en:false)=a.at(if en{"name_en"}else{"name"},default:"")
  let names(en:false)=authors.map(a=>{
    let name=display-name(a,en:en)
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(idx)
    if ok(name){[#name#if units.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let entries=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#idx(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if entries.len()>0{[(#entries.join([; ]))]}
  }
  let row(c,fs:9pt,pitch:16.8pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let pair(label,k,en:false)=if named and ok(get(k)){row([#text(font:if en{latin-serif}else{zh-strong})[#label] #get(k)],fs:8.5pt,pitch:12.3pt,font:if en{latin-serif}else{zh-serif})}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let paper=(width:595.4pt,height:825pt,margin:(x:54pt,top:72pt,bottom:72pt),
    header:context{
      if here().page()==1{
        set text(font:zh-serif,size:9pt)
        align(center,[中国机械工程])
        align(center,text(font:latin-serif)[China Mechanical Engineering])
        line(length:100%,stroke:.45pt)
      }
    },header-ascent:24pt,footer:none)
  set page(..paper,columns:2)
  set columns(gutter:21.25pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:8.8pt,spacing:8.8pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let front()={
    row(meta.title,fs:21pt,pitch:27pt,font:zh-serif,at:center,below:10.5pt)
    row(names(),fs:14pt,pitch:20pt,font:zh-kai,at:center)
    for u in units{row([#if units.len()>1{[#idx(u). ]}#u],fs:12pt,pitch:19.3pt,font:zh-kai,at:center)}
    if ok(sl("abstract")){row([#h(21pt)#text(font:zh-strong)[摘 要：]#sl("abstract")],fs:10.5pt,pitch:15.9pt,font:zh-kai,above:5.25pt)}
    if meta.keywords_list.len()>0{row([#h(21pt)#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,pitch:15.9pt,font:zh-kai)}
    if ok(get("classification")){row([#h(21pt)中图分类号：#get("classification")],fs:10.5pt,pitch:15.9pt)}
    row(get("title_en"),fs:14pt,pitch:19.3pt,font:latin-serif,weight:"bold",at:center,above:9.45pt)
    row(names(en:true),fs:10.5pt,pitch:15.9pt,font:latin-serif,at:center)
    for u in units{let tr=translated(u);if tr!=none{row([#if units.len()>1{[#idx(u). ]}#tr.name_en],fs:10.5pt,pitch:15.9pt,font:latin-serif,at:center)}}
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:15.9pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:15.9pt,font:latin-serif,below:16.8pt)}
  }
  let notes()={
    if named and ok(get("funding")){
      line(length:30%,stroke:.4pt)
      pair([基金项目：],"funding")
    }
  }
  let body=sl("body")
  let headings=body.at("children",default:(body,)).filter(x=>x.func()==heading)
  let first=headings.at(0,default:none)
  let no-intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..vs)=>{
    let vs=vs.pos()
    if no-intro and (headings.len()==1 or headings.at(1).depth==1){
      vs.enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")
    }else{vs.map(str).join(".")}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-strong,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:8.8pt,spacing:8.8pt,justify:false)
  show heading:set block(sticky:true,above:8.8pt,below:8.8pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure:set block(above:7.5pt,below:7.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-strong,size:9pt)
  set figure.caption(separator:h(.5em))
  set table(stroke:.4pt,align:center+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-caption-en-above
  let full-front()=block(width:100%,front())
  let has-notes=named and ok(get("funding"))
  context{
    let w=487.4pt
    let nh=if has-notes{measure(block(width:100%,notes()),width:w).height}else{0pt}
    let fits-footer=has-notes and nh<=44pt
    let footer()=context{if here().page()==1 and fits-footer{notes()}}
    let frame=(..paper,footer:footer(),footer-descent:4pt)
    set page(..frame,columns:2)
    if measure(full-front(),width:w).height+(if fits-footer{0pt}else{nh})+22pt>681pt{
      set page(..frame,columns:1)
      full-front()
      if has-notes and not fits-footer{notes()}
      set page(..frame,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,full-front())
      if has-notes and not fits-footer{notes()}
    }
    body
    let render-appendix(doc) = {
      counter(heading).update(0)
      set heading(supplement: [附录], numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
        content
      }
      if cuts.len() == 0 {
        heading(numbering: none)[附录 A]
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
    if ok(sl("appendix")){ render-appendix(sl("appendix")) }
    if named and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],fs:10.5pt,pitch:19.3pt)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献：],fs:9pt,pitch:15pt,font:zh-strong,above:15.25pt))
      render-bib(sl("bibliography"),size:8pt,leading:4pt)
    }
    if named and (ok(get("author_bio")) or ok(get("correspondence"))){
      if ok(get("author_bio")){row([#strong[作者简介：]#get("author_bio")],fs:8pt,pitch:12pt,above:6pt)}
      if ok(get("correspondence")){row([#strong[通信作者：]#get("correspondence")],fs:8pt,pitch:12pt)}
    }
  }
}
