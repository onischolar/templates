#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let english(u)=all.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(trans:false)=authors.map(a=>{
    let n=a.at(if trans{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(v=>v in units and (not trans or english(v)!=none)).dedup().map(id)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if trans{", "}else{"　"})
  let addresses(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>{
    [#if units.len()>1{[#id(u). ]}#if trans{english(u).name_en}else{u}]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false,space:5pt,indent:0pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:(amount:indent,all:true),leading:5pt,spacing:5pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let circle(n)=if n>0 and n<=20{str.from-unicode(0x245f+n)}else if n>20 and n<=35{str.from-unicode(0x3251+n - 21)}else if n>35 and n<=50{str.from-unicode(0x32b1+n - 36)}else{numbering("(1)",n)}
  
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:1em,leading:3pt,spacing:3pt,justify:true)
  row(meta.title,size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:14pt,font:zh-fangsong,a:center,sticky:true)}
  row(names(),size:14pt,font:zh-kai,a:center,sticky:units.len()>0)
  let addr=addresses()
  if addr.len()>0{row([（#addr.join("；")）],size:9pt,font:zh-kai,a:center,sticky:true)}
  if not meta.is_blind and (has(p("funding")) or has(p("author_bio"))){
    [#footnote(numbering:_=>[],{
      if has(p("funding")){[#strong[【基金项目】]#p("funding")];parbreak()}
      if has(p("author_bio")){[#strong[【作者简介】]#p("author_bio")]}
    }) <ahc-metadata-note>]
  }
  if has(s("abstract")){row([#strong[【摘　要】]#s("abstract")],size:9pt,font:zh-kai,indent:2em)}
  if meta.keywords_list.len()>0{row([#strong[【关键词】]#meta.keywords_list.join("；")],size:9pt,font:zh-kai,indent:2em)}
  if has(p("clc")){row([#strong[【中图分类号】]#p("clc")],size:9pt,indent:2em)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("1.",n.last())}
    else if n.len()==3{numbering("（1）",n.last())}
    else{numbering("(1)",n.last())}
  })
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-kai,size:12pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:it=>{
    let intro=it.level==1 and it.body in ([引言],[前言],[绪论])
    let concluding=it.level==1 and it.body in ([结语],[结论],[余论])
    if intro{counter(heading).update(0)}
    block(width:100%,above:8pt,below:5pt,sticky:true,align(if it.level<=2{center}else{left},[
      #if not intro and not concluding and it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
      #it.body
    ]))
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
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
  if has(s("appendix")){render-appendix(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  // Author-supplied independent reading lists may be included; citations themselves are page notes.
  if has(s("bib_manual")){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    render-bib(s("bib_manual"),size:9pt,leading:4.5pt,hanging-indent:2em)
  }
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
  if has(p("subtitle_en")){row([— #p("subtitle_en")],size:12pt,font:latin-serif,bold:true,a:center,sticky:true)}
  row(names(trans:true),size:10.5pt,font:latin-serif,a:center,sticky:true)
  let eaddr=addresses(trans:true)
  if eaddr.len()>0{row([(#eaddr.join("; "))],size:9pt,font:latin-serif,a:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.5pt,indent:2em)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,indent:2em)}
}
