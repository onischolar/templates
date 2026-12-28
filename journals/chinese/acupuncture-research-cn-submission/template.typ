#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflicts","anonymous_conflicts"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(ok).dedup()
  let translated(u)=raw.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(no)
    if ok(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#no(u) ]}#if en{translated(u).name_en}else{u}
    ])
    if list.len()>0{[(#list.join(if en{"; "}else{"；"}))]}
  }
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false,pitch:13pt,inset:0pt)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,inset:(x:inset),{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - size),spacing:calc.max(1pt,pitch - size),justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:28mm,bottom:21mm),numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2.55pt,spacing:2.55pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.45pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  let email=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
  let contact=if ok(g("corresponding")){g("corresponding")}else{email}
  let byline-note=if not blind{
    (
      if ok(g("funding")){[#strong[项目来源：]#g("funding")]},
      if ok(contact){[#strong[通信作者：]#contact]}
    ).filter(ok).join(linebreak())
  }
  row(meta.title,size:21pt,pitch:25.5pt,pos:center,below:15.75pt,sticky:true,inset:10.5pt)
  if ok(names()) or ok(byline-note){
    row([#names()#if ok(byline-note){footnote(numbering:"*",byline-note)}],font:zh-kai,pos:center,sticky:true,inset:21pt)
  }
  row(addresses(),pos:center,inset:21pt)
  let structured(en:false)={
    let main=s(if en{"abstract-en"}else{"abstract"})
    let extras=("methods","results","conclusion").map(k=>g(k+if en{"_en"}else{"_zh"}))
    let labels=if en{("Methods","Results","Conclusion")}else{("方法：","结果：","结论：")}
    if ok(main) or extras.any(ok){
      let c=(
        if ok(main){[#if extras.any(ok){strong(if en{"Objective "}else{"目的："})}#main]},
        ..extras.enumerate().map(((i,v))=>if ok(v){[#strong(labels.at(i))#if en{h(.5em)}#v]}),
      ).filter(ok)
      row([#text(font:if en{latin-sans}else{zh-strong})[#strong(if en{"【ABSTRACT】"}else{"【摘　要】"})] #c.join(h(.4em))],
        size:if en{9pt}else{10.5pt},pitch:if en{11.3pt}else{13pt},
        font:if en{latin-sans}else{zh-kai},above:if en{0pt}else{15.75pt})
    }
  }
  structured()
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong)[【关键词】] #meta.keywords_list.join("；")],font:zh-kai,below:2.65pt)
  }
  row(g("title_en"),size:12pt,pitch:14pt,font:latin-serif,weight:"bold",above:10.5pt,sticky:true)
  row(names(en:true),size:9pt,pitch:11.2pt,font:latin-serif,sticky:true)
  row(addresses(en:true),size:9pt,pitch:11.2pt,font:latin-serif)
  structured(en:true)
  if meta.keywords_en_list.len()>0{
    row([#strong[【KEYWORDS】] #meta.keywords_en_list.join("； ")],font:latin-sans,size:9pt,pitch:11.3pt,below:13.65pt)
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:2.55pt,spacing:2.55pt,justify:false)
  show heading:set block(above:2.55pt,below:2.55pt,sticky:true)
  show heading.where(level:1):set block(above:10.5pt,below:2.55pt,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[前言],[Introduction]){
    counter(heading).update(0)
    heading(level:1,numbering:none)[#h(0pt)#it.body]
  }else{it}
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:10.5pt,below:10.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if ok(s("body")){s("body")}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if ok(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if not blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,sticky:true);s("acknowledgements")}
  if ok(g("conflicts")){row([#text(font:zh-strong)[利益冲突] #g("conflicts")],size:9pt,pitch:11.5pt,above:5pt)}
  if ok(s("bibliography")){
    row([参考文献],size:12pt,pitch:14.5pt,font:zh-strong,above:10.5pt,below:3pt,sticky:true)
    render-bib(s("bibliography"),size:8pt,leading:2.2pt,hanging-indent:2em)
  }
}
