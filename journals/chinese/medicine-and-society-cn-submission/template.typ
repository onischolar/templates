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
    if ok(name){[#name#if units.len()>1 and ns.len()>0{super(ns.join(","))}#if a.name==get("corresponding_name") and ok(get("corresponding_name")){super("*")}]}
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
  let pair(label,k,en:false)=if named and ok(get(k)){row([#text(font:if en{latin-serif}else{zh-strong})[#label] #get(k)],fs:9pt,pitch:13pt,font:if en{latin-serif}else{zh-serif})}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let col-count=if get("layout")=="单栏"{1}else{2}
  let paper=(paper:"a4",margin:(x:54pt,top:48pt,bottom:66pt),numbering:"1",number-align:center)
  set page(..paper,columns:col-count)
  set columns(gutter:21pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:6pt,spacing:6pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let front()={
    if named and ok(get("contact")){row(get("contact"),fs:9pt,pitch:14pt,at:left,below:8pt)}
    row(meta.title,fs:18pt,pitch:24pt,font:zh-serif,weight:"bold",at:center,below:10.5pt)
    row(names(),fs:12pt,pitch:18pt,font:zh-kai,at:center)
    row(addresses(),fs:9pt,pitch:14pt,font:zh-serif,at:center)
    if ok(sl("abstract")){row([#h(21pt)#text(font:zh-strong,size:9pt)[摘 要：]#sl("abstract")],fs:9pt,pitch:14pt,font:zh-serif,above:5.25pt)}
    if meta.keywords_list.len()>0{row([#h(21pt)#text(font:zh-strong,size:9pt)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:14pt,font:zh-serif)}
    if ok(get("classification")){row([#text(font:zh-strong)[中图分类号：]#get("classification")],fs:9pt,pitch:14pt)}
    if ok(get("document_code")){row([#text(font:zh-strong)[文献标识码：]#get("document_code")],fs:9pt,pitch:14pt)}
    row(get("title_en"),fs:12pt,pitch:18pt,font:latin-serif,weight:"bold",at:center,above:9.45pt)
    if authors.len()>0{
      let a=authors.first()
      let en=a.at("name_en",default:"")
      if ok(en){row(en + (if authors.len()>1{" et al"}else{""}),fs:10.5pt,pitch:15pt,font:latin-serif,at:center)}
      let un=a.affiliation_list.map(x=>x.at("name_en",default:"")).filter(ok)
      if un.len()>0{row([#un.join("; ")],fs:9pt,pitch:14pt,font:latin-serif,at:center)}
    }
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:16.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:16.5pt,font:latin-serif,below:16.8pt)}
  }
  let notes()={
    if named{
      pair([基金项目：],"funding")
      pair([第一作者：],"author_bio")
      pair([通讯作者：],"correspondence")
    }
  }
  let body=sl("body")
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading.where(level:1):set block(sticky:true,above:5pt,below:6pt)
  show heading.where(level:2):set block(sticky:true,above:5pt,below:6pt)
  show heading.where(level:3): hd=>context{
    [#if hd.numbering!=none{numbering(hd.numbering,..counter(heading).at(hd.location()))}#h(.5em)#hd.body。]
  }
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
  set table(align:center+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)

  context{
    let n=measure(block(width:100%,notes()),width:487pt).height
    let present=named and (ok(get("funding")) or ok(get("author_bio")) or ok(get("correspondence")))
    let short=present and n<=35pt
    let footer()=context{
      if here().page()==1 and short{notes()}
      align(center,text(font:latin-serif,size:9pt)[#counter(page).display("1")])
    }
    let frame=(..paper,footer:footer(),footer-descent:12pt)
    set page(..frame,columns:col-count)
    let full-front()=block(width:100%,front())
    if col-count==1{
      full-front()
      if present and not short{notes()}
    }else if measure(full-front(),width:487pt).height+(if short{0pt}else{n})+22pt>730pt{
      set page(..frame,columns:1)
      full-front()
      if present and not short{notes()}
      set page(..frame,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:9pt,full-front())
      if present and not short{notes()}
    }

    oni-run-in-headings(body,levels:(3,))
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
    if ok(sl("appendix")){
      render-appendix(sl("appendix"),flow:x=>oni-run-in-headings(x,levels:(3,)))
    }
    if named and ok(sl("acknowledgements")){row([#text(font:zh-strong)[致谢：]#sl("acknowledgements")],fs:9pt,pitch:14pt,font:zh-kai)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献：],fs:9pt,pitch:15pt,font:zh-strong,above:15.25pt))
      render-bib(sl("bibliography"),size:9pt,leading:4pt)
    }
  }
}
