#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all-units.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(no)
    if ok(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if ok(g("corresponding_name")) and a.name==g("corresponding_name"){super([▲])}]}
  }).filter(ok).join(if en{"  "}else{"　"})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#no(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if list.len()>0{[(#list.join(if en{[；]}else{[；]}))]}
  }
  let ink=black
  let row(c,size:9pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:if size>14pt{6pt}else{calc.max(2pt,13.25pt-size)},spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:24mm,top:32mm,bottom:20mm),columns:2,
    header:context {
      set text(font:zh-kai,size:8.5pt)
      align(left,[交通信息与安全])
      line(length:100%,stroke:.5pt)
    },
    numbering:"1",number-align:center)
  set columns(gutter:24pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let front={
    row([#meta.title#if not blind and ok(g("funding")){super([\*])}],size:20pt,font:zh-serif,weight:"bold",pos:center,above:20pt,below:16pt,sticky:true)
    row(names(),size:12pt,font:zh-kai,pos:center,below:5pt,sticky:true)
    row(addresses(),size:9pt,pos:center,below:10pt)
    if ok(s("abstract")){row([#text(font:zh-strong)[摘 要：]#s("abstract")],size:9pt)}
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt,above:4pt)
    }
    let codes=(
      if ok(g("clc")){[#text(font:zh-strong)[中图分类号：]#g("clc")]},
      if ok(g("doc_code")){[#text(font:zh-strong)[文献标识码：]#g("doc_code")]},
      if not blind and ok(g("doi")){[doi：#g("doi")]},
    ).filter(ok)
    if codes.len()>0{row(codes.join(h(1em)),size:9pt)}
    row(g("title_en"),size:14pt,font:latin-serif,weight:"bold",pos:center,above:12pt,below:8pt,sticky:true)
    row(names(en:true),size:12pt,font:latin-serif,pos:center,sticky:true)
    row(addresses(en:true),font:latin-serif,pos:center,below:10pt)
    if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:9pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif,above:5pt)
    }
  }
  let notes={
    if not blind{
      if ok(g("funding")){row([\* #g("funding")],size:9pt)}
      if ok(g("bio")){row([#text(font:zh-strong)[第一作者简介：]#g("bio")],size:9pt)}
      else if authors.len()>0 and ok(authors.first().at("email",default:"")){
        row([第一作者 E-mail：#authors.first().email],size:9pt)
      }
      let email=authors.filter(a=>ok(g("corresponding_name")) and a.name==g("corresponding_name"))
        .map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
      let contact=if ok(g("corresponding")){g("corresponding")}else{email}
      if ok(contact){row([▲ #text(font:zh-strong)[通信作者：]#contact],size:9pt)}
    }
  }
  if g("front_mode")=="separate"{
    page(columns:1,{
      front
      if ok(notes){v(12pt);line(length:38%,stroke:.5pt);notes}
    })
  }else{
    place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
    if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:38%,stroke:.5pt);notes
    }))}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-kai,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:13pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-kai)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[前言],[Introduction]){
    counter(heading).update(0)
    heading(level:1,numbering:none)[0 #h(.5em)#it.body]
  }else{it}
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:8pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){render-appendix(s("appendix"))}
  if not blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,sticky:true);s("acknowledgements")}
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参考文献#linebreak()#text(font:latin-serif,size:8pt)[References]],size:10pt,font:zh-strong,pos:center,above:8pt,below:8pt,sticky:true)
    {
      set par(justify:false)
      render-bib(s("bibliography"),size:8pt,leading:3pt,hanging-indent:2em)
    }
  }
  if ok(s("symbol-explanations")){row([符号说明],font:zh-strong,sticky:true);s("symbol-explanations")}
}
