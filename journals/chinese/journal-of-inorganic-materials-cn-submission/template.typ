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
  let display-name(a,en:false)={
    if en{
      let n=a.at("name_en",default:"")
      let s=n.split(" ").filter(ok)
      if s.len()>1{[#upper(s.first()) #s.slice(1).join(" ")]}else{n}
    }else{
      let n=a.name
      if n.clusters().len()==2 and n.codepoints().all(x=>str.to-unicode(x) > 0x4e00 and str.to-unicode(x) < 0x9fff){n.clusters().join(" ")}else{n}
    }
  }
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
  let paper=(paper:"a4",margin:(x:18mm,top:22mm,bottom:29mm),
    header:context{
      set text(font:zh-serif,size:9pt)
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),[],[无机材料学报],counter(page).display())
      line(length:100%,stroke:.45pt)
    },header-ascent:15pt,footer:none)
  set page(..paper,columns:2)
  set columns(gutter:6.5mm)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:4pt,spacing:4pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let front()={
    row(meta.title,fs:18pt,pitch:26pt,font:zh-strong,weight:"bold",at:center,above:12pt,below:12pt)
    row(names(),fs:12pt,pitch:19pt,font:zh-fangsong,at:center)
    row(addresses(),fs:9pt,pitch:15pt,at:center,below:6pt)
    if ok(sl("abstract")){row([#text(font:zh-strong)[摘 要：]#sl("abstract")],fs:9pt,pitch:14.4pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关 键 词：]#meta.keywords_list.join("；")],fs:9pt,pitch:14.4pt)}
    let codes=(if ok(get("classification")){[中图分类号：#get("classification")]}else{[]},if ok(get("document_code")){[文献标志码：#get("document_code")]}else{[]}).filter(ok)
    if codes.len()>0{row(codes.join(h(2em)),fs:9pt,pitch:14.4pt)}
    row(get("title_en"),fs:14pt,pitch:21pt,font:latin-serif,weight:"bold",at:center,above:15pt,below:8pt)
    row(names(en:true),fs:10.5pt,pitch:16.8pt,font:latin-serif,at:center)
    row(addresses(en:true),fs:9pt,pitch:14.4pt,font:latin-serif,at:center,below:6pt)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:9.5pt,pitch:16.8pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:9.5pt,pitch:16.8pt,font:latin-serif)}
  }
  let notes()={
    if named and ("funding","funding_en","author_bio","author_bio_en","correspondence","correspondence_en").map(get).any(ok){
      line(length:100%,stroke:.4pt)
      pair([基金项目：],"funding")
      pair([], "funding_en",en:true)
      pair([作者简介：],"author_bio")
      pair([], "author_bio_en",en:true)
      pair([通信作者：],"correspondence")
      pair([], "correspondence_en",en:true)
    }
  }
  let body=sl("body")
  let headings=body.at("children",default:(body,)).filter(x=>x.func()==heading)
  let first=headings.at(0,default:none)
  let no-intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (headings.len()==1 or headings.at(1).depth==1)
  set heading(numbering:(..vs)=>{
    let vs=vs.pos()
    vs.map(str).join(".")
  })
  show heading:t=>context{
    if not (no-intro and t.depth==1 and t.body==first.body){
      let n=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
      block(width:100%,sticky:true,above:9pt,below:6pt,row([#if n!=[]{n;h(.7em)}#t.body],fs:if t.depth==1{12pt}else{10.5pt},pitch:16pt,font:zh-strong,weight:"bold"))
    }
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
  // Caption alignment is local; the native figure remains unwrapped.
  show figure.where(kind:image):f=>{
    show figure.caption:c=>block(width:100%,align(if f.scope=="parent"{center}else{left},c))
    f
  }
  show figure.where(kind:table):f=>{
    show figure.caption:set align(center)
    f
  }
  set figure.caption(separator:h(.5em))
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:latin-serif+zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show:oni-caption-en-above
  let full-front()=block(width:100%,inset:(x:18pt),front())
  let has-notes=named and ("funding","funding_en","author_bio","author_bio_en","correspondence","correspondence_en").map(get).any(ok)
  context{
    let w=174mm
    let nh=if has-notes{measure(block(width:100%,notes()),width:w).height}else{0pt}
    // Keep the first-page administrative notes in the actual page footer.
    // Longer user-filled notes flow as ordinary content rather than overlap the body.
    let fits-footer=has-notes and nh<=64pt
    let footer()=context{
      if here().page()==1 and fits-footer{notes()}
    }
    let frame=(..paper,footer:footer(),footer-descent:4pt)
    set page(..frame,columns:2)
    // A front section longer than the available leaf is a natural single-column page run.
    if measure(full-front(),width:w).height+(if fits-footer{0pt}else{nh})+22pt>697pt{
      set page(..frame,columns:1)
      full-front()
      if has-notes and not fits-footer{notes()}
      set page(..frame,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:10pt,full-front())
      if has-notes and not fits-footer{notes()}
    }
    let content-body=body
    let unnumbered-parent=false
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading{
        if item.depth==1{unnumbered-parent=no-intro and item.body==first.body}
        if item.depth==1 and unnumbered-parent{{set heading(numbering:none);item}}else{item}
      }else{item}
    }
    if named and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],fs:10.5pt,pitch:14.5pt)}
    if ok(get("supplement_url")){heading(numbering:none)[补充材料];row([本文相关补充材料：#get("supplement_url")],fs:10.5pt,pitch:14.5pt)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献：],fs:11.5pt,pitch:15pt,font:zh-strong,weight:"bold",above:7pt,below:4pt))
      render-bib(sl("bibliography"),size:8pt,leading:2.1pt)
    }
    if ok(sl("appendix")){
      pagebreak(weak:true)
      place(top,scope:"parent",float:true,clearance:10pt,block(width:100%,{
        row([补充材料],fs:11.5pt,pitch:16pt,font:zh-strong,weight:"bold")
        row(meta.title,fs:18pt,pitch:26pt,font:zh-strong,weight:"bold",at:center,above:10pt,below:8pt)
        row(names(),fs:10.5pt,pitch:16pt,font:zh-fangsong,at:center)
        row(addresses(),fs:9pt,pitch:14.4pt,at:center)
      }))
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set heading(numbering:"S1.1")
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      sl("appendix")
    }
  }
}
