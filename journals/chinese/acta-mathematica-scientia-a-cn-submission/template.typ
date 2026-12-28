#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(idx)
    if ok(n){[#n#if units.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(ok).join(if en{", "}else{[ #h(.6em)]})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#idx(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:16pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:72pt),numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  show link:set text(fill:black)
  show strong:set text(weight:"bold")
  set heading(numbering:(..ns)=>{
    let ns=ns.pos()
    ns.map(str).join(".")+if ns.len()==1{"."}else{""}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6.5pt,spacing:6.5pt)
  show heading:set block(sticky:true,above:6.5pt,below:6.5pt)
  set math.equation(numbering:"(1)")
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6.5pt,below:6.5pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row([#meta.title#if named and ok(get("funding")){super("*")}],fs:18pt,pitch:25pt,font:zh-strong,weight:"bold",at:center,below:12pt)
  row(names(),fs:12pt,pitch:20pt,font:zh-serif,at:center)
  row(addresses(),fs:9pt,pitch:14pt,at:center,below:10pt)
  if named and ok(get("email")){row([E-mail: #get("email")],fs:9pt,pitch:14pt,at:center)}
  if named and (get("funding"),get("author_bio")).any(ok){
    place(bottom,float:true,clearance:12pt,{
      line(length:25%,stroke:.4pt)
      if ok(get("funding")){row([#text("*")基金项目：#get("funding")],fs:9pt,pitch:13pt)}
      if ok(get("author_bio")){row([作者简介：#get("author_bio")],fs:9pt,pitch:13pt)}
    })
  }
  if ok(sl("abstract")){row([#text(font:zh-strong)[摘要：]#sl("abstract")],fs:10.5pt,pitch:16pt,font:zh-serif)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,pitch:16pt,font:zh-serif)}
  if ok(get("msc")){row([#strong[MR主题分类号：]#get("msc")],fs:10pt,pitch:15pt)}
  if ok(get("clc")){row([#strong[中图分类号：]#get("clc")],fs:10pt,pitch:15pt)}
  if ok(get("title_en")){block(sticky:true,row(get("title_en"),fs:12pt,pitch:18pt,font:latin-serif,weight:"bold",at:center,above:12pt))}
  if ok(names(en:true)){row(names(en:true),fs:10.5pt,pitch:16pt,font:latin-serif,at:center)}
  if ok(addresses(en:true)){row(addresses(en:true),fs:9pt,pitch:14pt,font:latin-serif,at:center)}
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:16pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:16pt,font:latin-serif)}

  if ok(get("msc")){row([#strong[MSC: ]#get("msc")],fs:10pt,pitch:15pt,font:latin-serif)}
  v(10pt)
  sl("body")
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
  if ok(sl("appendix")){render-appendix(sl("appendix"), bare:{heading(numbering:none)[附录]})}
  if named and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献],fs:12pt,pitch:17pt,font:zh-strong,at:center,above:10pt,below:6pt))
    render-bib(sl("bibliography"),size:9pt,leading:5pt)
  }
}
