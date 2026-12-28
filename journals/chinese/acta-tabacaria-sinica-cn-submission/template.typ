#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let allunits=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=allunits.dedup(key:u=>u.name)
  let enunit(u)=allunits.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#if en {a.name_en}else{a.name}#if ids.len()>0 or (en and a.at("corresponding",default:false)) {
      super([#if ids.len()>0 {ids.join(",")}#if en and a.at("corresponding",default:false) {"*"}])
    }]
  }).join(if en {[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #(i+1) #if en {enunit(u).name_en}else{u.name}
  ]).join(linebreak())
  let row(c,size:14pt,font:zh-serif,pos:left,above:4pt,below:4pt,bold:false)=block(width:100%,above:above,below:below,{
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:pos==left)
    align(pos,text(c,font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt))
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:70.9pt,right:56.7pt,top:56.7pt,bottom:56.7pt),
    numbering:"1",number-align:right+bottom,footer-descent:8pt)
  set text(font:latin-serif.slice(0,3)+zh-serif,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#a.name，Email：#a.email])
  let info=if named {
    (
      if has(g("funding")) {[#strong[基金项目：]#g("funding")]}else{none},
      if has(g("author_bio")) {[#strong[作者简介：]#g("author_bio")]}else{none},
      if has(g("corresponding_details")) {[#strong[通讯作者：]#g("corresponding_details")]}
      else if corr.len()>0 {[#strong[通讯作者：]#corr.join([；])]}else{none},
      if has(g("received_date")) {[#strong[收稿日期：]#g("received_date")]}else{none}
    ).filter(has)
  }else{()}
  if info.len()>0 {
    for item in info {row(item,size:10.5pt,above:4pt,below:5pt)}
    pagebreak(weak:true)
  }
  row(meta.title,size:18pt,font:zh-strong,pos:center,bold:true,above:9pt,below:13pt)
  if authors.len()>0 {row(names(),size:14pt,pos:center,below:7pt)}
  if units.len()>0 {row(addresses(),size:12pt,pos:center,below:9pt)}
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")],size:14pt)}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:14pt)}
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    pagebreak(weak:true)
    if has(g("title_en")) {row(g("title_en"),size:16pt,font:latin-serif,pos:center,bold:true,above:7pt,below:12pt)}
    if authors.any(a=>has(a.at("name_en",default:""))) {row(names(en:true),size:12pt,font:latin-serif,pos:center)}
    if units.any(u=>enunit(u)!=none) {row(addresses(en:true),size:12pt,font:latin-serif,pos:center,below:8pt)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],size:10.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],size:10.5pt,font:latin-serif)}
  }
  let heading-num(..ns)={
    let xs=ns.pos();(str(calc.max(0,xs.first()-1)),..xs.slice(1).map(str)).join(".")
  }
  set heading(numbering:heading-num)
  show heading:it=>block(width:100%,sticky:true,above:9pt,below:7pt,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:true)
    let mark=if it.numbering!=none {context [#counter(heading).display(it.numbering)#h(1em)]}else{[]}
    text(font:zh-strong,size:14pt,weight:"bold",[#mark#it.body])
  })
  set footnote.entry(indent:0pt,gap:4pt,clearance:10pt)
  show footnote.entry:set text(size:10.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure:set block(above:7pt,below:7pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table:set text(size:10.5pt,font:zh-serif)
  show table:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  set math.equation(numbering:"(1)",supplement:[式])
  slots.body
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
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    pagebreak(weak:true)
    heading(numbering:none)[参考文献]
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if (tr.len()>0 or overrides.len()>0) and slots.bib_entries.len()>0 {
      let entries=slots.bib_entries.map(e=>{
        let o=overrides.find(x=>x.first()==e.key)
        let v=tr.find(x=>x.first()==e.key)
        if o!=none {e.insert("body",if e.label==none {[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        if e.lang=="zh" and v!=none {e.insert("body",[#e.body#linebreak()#text(v.last(),font:latin-serif)])}
        e
      })
      set text(size:12pt)
      render-bib(s("bib_manual"),size:12pt,leading:5.5pt)
      oni-bib-default(entries:entries,leading:5.5pt)
    }else{render-bib(s("bibliography"),size:12pt,leading:5.5pt)}
  }
}
