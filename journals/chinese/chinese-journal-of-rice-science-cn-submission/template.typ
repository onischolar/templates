#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show:oni-academic-defaults
  show:oni-caption-en-above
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
    if ok(name){[#name#if units.len()>1 and ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]}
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
  let paper=(paper:"a4",margin:(x:56.7pt,top:80pt,bottom:60pt),numbering:"1",number-align:center)
  set page(..paper,columns:col-count)
  set columns(gutter:19.1pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5pt,spacing:5pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let front()={
    row(meta.title,fs:18pt,pitch:22pt,font:zh-strong,weight:"bold",at:left,below:8pt)
    row(names(),fs:12pt,pitch:17pt,font:zh-fangsong,at:left)
    row(addresses(),fs:7.5pt,pitch:12pt,font:zh-serif,at:left)
    row(get("title_en"),fs:12pt,pitch:15pt,font:latin-serif,weight:"bold",at:left,above:10pt)
    row(names(en:true),fs:10.5pt,pitch:15pt,font:latin-serif,at:left)
    row(addresses(en:true),fs:7.5pt,pitch:12pt,font:latin-serif,at:left)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:9pt,pitch:13pt,font:latin-serif,above:8pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:9pt,pitch:13pt,font:latin-serif,below:8pt)}
    if ok(sl("abstract")){row([#text(font:zh-strong)[摘 要：]#sl("abstract")],fs:9pt,pitch:13pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:13pt)}
  }
  let notes()={
    if named{
      pair([收稿日期：],"received_date")
      pair([修回日期：],"revised_date")
      pair([基金项目：],"funding")
      pair([第一作者：],"author_bio")
      pair([通讯作者：],"correspondence")
      pair([联系方式：],"contact")
    }
  }
  let body=sl("body")
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:5pt,below:6pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,weight:"regular",size:10.5pt)
  show heading.where(level:1):h=>context{
    let first=query(heading.where(level:1)).first(default:none)
    if first!=none and first.location()==h.location() and h.body in ([引言],[前言],[Introduction]){
      counter(heading).update(0)
    }else{h}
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
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:zh-strong,size:9pt)
  set figure.caption(separator:h(.5em))
  set table(align:(x,y)=>if y==0{center+top}else{left+top},inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)

  context{
    let present=named and ("funding","author_bio","correspondence","contact","received_date","revised_date").any(k=>ok(get(k)))
    set footnote(numbering:n=>str(calc.max(1,n - int(present))))
    set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:3pt,clearance:10pt)
    let frame=paper
    set page(..frame,columns:col-count)
    let full-front()=block(width:100%,front())
    if col-count==1{
      full-front()
    }else if measure(full-front(),width:481.8pt).height+22pt>680pt{
      set page(..frame,columns:1)
      full-front()
      if present{footnote(numbering:_=>[],notes())}
      set page(..frame,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:9pt,full-front())
    }
    if present and (col-count==1 or measure(full-front(),width:481.8pt).height+22pt<=680pt){
      footnote(numbering:_=>[],notes())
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
    if named and ok(sl("acknowledgements")){row([#text(font:zh-strong)[谢辞：]#sl("acknowledgements")],fs:9pt,pitch:14pt,font:zh-kai)}
    if ok(get("ai_disclosure")){row([#strong[AI使用说明：]#get("ai_disclosure")],fs:9pt,pitch:13pt)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献：],fs:9pt,pitch:15pt,font:zh-strong,above:15.25pt))
      render-bib(sl("bibliography"),size:9pt,leading:2.5pt,hanging-indent:22pt)
    }
  }
}
