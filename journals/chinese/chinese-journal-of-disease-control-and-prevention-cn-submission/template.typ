#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("conflicts","anonymous_conflicts"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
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
  let names(en:false)=authors.map(a=>a.at(if en{"name_en"}else{"name"},default:""))
    .filter(ok).join(if en{", "}else{"  "})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translated(u)!=none).map(u=>{
      let people=authors.filter(a=>u in a.affiliation_list.map(x=>x.name))
        .map(a=>a.at(if en{"name_en"}else{"name"},default:"")).filter(ok)
      [#if en{translated(u).name_en}else{u}#if people.len()>0{[(#people.join(if en{", "}else{"、"}))]}]
    })
    list.join(if en{"; "}else{"；"})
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
  set page(paper:"a4",margin:(x:20mm,top:25mm,bottom:20mm),columns:2,
    header:context {
      set text(font:zh-serif,size:8.8pt)
      align(left,[中华疾病控制杂志])
      line(length:100%,stroke:.5pt)
    },
    numbering:"1",number-align:center)
  set columns(gutter:22pt)
  set text(font:zh-serif,size:10.3pt,lang:"zh",top-edge:10.3pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.4pt,spacing:5.4pt,justify:true)
  let structured(en:false)={
    let main=s(if en{"abstract-en"}else{"abstract"})
    let extras=("methods","results","conclusion").map(k=>g(k+if en{"_en"}else{"_zh"}))
    let labels=if en{("Methods","Results","Conclusions")}else{("方法","结果","结论")}
    if ok(main) or extras.any(ok){
      let c=(
        if ok(main){[#if extras.any(ok){strong(if en{"Objective "}else{"目的　"})}#main]},
        ..extras.enumerate().map(((i,v))=>if ok(v){[#strong(labels.at(i))#h(.5em)#v]}),
      ).filter(ok)
      row([#strong(if en{"【Abstract】"}else{"【摘要】"})#h(.5em)#c.join(h(.8em))],
        size:8.8pt,font:if en{latin-serif}else{zh-serif},above:8pt)
    }
  }
  let front={
    row(meta.title,size:19.7pt,font:zh-serif,pos:left,above:18pt,below:12pt,sticky:true)
    row(names(),size:10.3pt,font:zh-kai,pos:left,below:4pt,sticky:true)
    row(addresses(),font:zh-kai,size:10.3pt,pos:left,below:3pt)
    if not blind and ok(g("corresponding")){row([通信作者：#g("corresponding")],font:zh-kai,size:10.3pt)}
    if not blind and ok(g("doi")){row([DOI：#g("doi")],size:10.3pt)}
    structured()
    if meta.keywords_list.len()>0{row([#strong[【关键词】] #meta.keywords_list.join("；")],size:8.8pt,above:4pt)}
    let codes=(
      if ok(g("clc")){[#strong[【中图分类号】] #g("clc")]},
      if ok(g("clc")){[#strong[【文献标识码】] A]},
      if not blind and ok(g("article_no")){[#strong[【文章编号】] #g("article_no")]},
    ).filter(ok)
    if codes.len()>0{row(codes.join(h(1em)),size:8.8pt)}
    if not blind and ok(g("funding")){row([基金项目：#g("funding")],size:8.8pt)}
    row(g("title_en"),size:9pt,font:latin-serif,weight:"bold",pos:left,above:11pt,below:4pt,sticky:true)
    row(names(en:true),size:8.8pt,font:latin-serif,pos:left,sticky:true)
    row(addresses(en:true),size:8.8pt,font:latin-serif,pos:left,below:3pt)
    if not blind and ok(g("corresponding_en")){row([Corresponding author: #g("corresponding_en")],size:8.8pt,font:latin-serif)}
    structured(en:true)
    if meta.keywords_en_list.len()>0{row([#strong[【Keywords】] #meta.keywords_en_list.join("; ")],size:8.8pt,font:latin-serif,above:4pt)}
    if not blind and ok(g("funding_en")){row([Fund program: #g("funding_en")],size:8.8pt,font:latin-serif)}
  }
  if g("front_mode")=="separate"{ page(columns:1,front) }
  else{place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,front))}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.3pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:10.3pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[前言],[Introduction]){
    counter(heading).update(0)
    heading(level:1,numbering:none)[#h(0pt)#it.body]
  }else{it}
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.8pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:7.8pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:8pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){render-appendix(s("appendix"))}
  if not blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,sticky:true);s("acknowledgements")}
  if not blind and ok(g("ethics")){row([伦理及知情同意：#g("ethics")],size:9pt,above:5pt)}
  if ok(g("conflicts")){row([#text(font:zh-strong)[利益冲突] #g("conflicts")],size:9pt,above:5pt)}
  if not blind and ok(g("contributions")){row([#text(font:zh-strong)[作者贡献] #g("contributions")],size:9pt)}
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参 考 文 献],size:10.3pt,font:zh-strong,pos:center,above:8pt,below:8pt,sticky:true)
    {
      set par(justify:false)
      render-bib(s("bibliography"),size:7.8pt,leading:4pt,hanging-indent:2em)
    }
  }
}
