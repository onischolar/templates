#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let exists(v) = v not in (none,"",[],[ ])
  let field(k) = meta.at(k,default:"")
  let section(k) = slots.at(k,default:none)
  let people=if meta.is_blind {()} else {meta.authors}
  let affiliations=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgnames=affiliations.map(u=>u.name).filter(exists).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  let paper=(paper:"a4",margin:(x:19mm,y:25mm),numbering:"1",number-align:bottom+center)
  set page(..paper,columns:2)
  set columns(gutter:7.48mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:.85em,bottom-edge:.15em)
  set par(first-line-indent:(amount:2em,all:true),leading:5.2pt,spacing:5.2pt,justify:true)
  let person(a,english:false)={
    let en=a.at("name_en",default:"")
    if english and exists(en){en}else{a.name}
    let indices=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in orgnames).dedup()
    if orgnames.len()>1 and indices.len()>0{super(indices.map(n=>str(orgnames.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let institutions(english:false)={
    let results=()
    for (i,n) in orgnames.enumerate(){
      let translated=affiliations.find(u=>u.name==n and exists(u.at("name_en",default:"")))
      let value=if english{if translated!=none{translated.name_en}else{none}}else{n}
      if exists(value){results.push(if orgnames.len()>1{[#(i+1). #value]}else{value})}
    }
    results.join(linebreak())
  }
  let centered(content,font:zh-serif,size:10.5pt,weight:"regular",above:0pt,below:6pt,sticky:true)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.2pt,spacing:5.2pt,justify:false)
    align(center,content)
  })
  let intro-line(title,content,english:false,indent:0pt,after:5.2pt)=block(width:100%,above:0pt,below:after,{
    set text(font:if english{latin-serif}else{zh-serif},size:if english{9pt}else{10.5pt})
    set par(first-line-indent:indent,leading:5pt,spacing:5pt,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",title)
    content
  })
  let notes=()
  if not meta.is_blind{
    for (k,title) in (("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通信地址：")){
      if exists(field(k)){notes.push([#title#field(k)])}
    }
  }
  let has-note=notes.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - (if has-note{1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  let front()={
    centered(meta.title,font:zh-strong,size:18pt,weight:"bold",above:15pt,below:20pt)
    if people.len()>0{
      centered(people.map(a=>person(a)).join("，"),font:zh-kai,size:10.5pt,above:6pt,below:7.8pt)
      if orgnames.len()>0{centered([( #institutions() )],font:zh-kai,size:10.5pt,sticky:false,below:7.8pt)}
    }
    if exists(section("abstract")){intro-line("摘　要：",section("abstract"),indent:2em)}
    if meta.keywords_list.len()>0{intro-line("关键词：",meta.keywords_list.join("；"),after:4pt)}
    let catalog=()
    for (k,t) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
      if exists(field(k)){catalog.push([#t#field(k)])}
    }
    if catalog.len()>0{intro-line("",catalog.join(h(1em)))}
    if exists(field("doi")){intro-line("DOI: ",field("doi"),english:true)}
    if exists(field("title_en")){
      centered(field("title_en"),font:latin-serif,size:14pt,weight:"bold",above:15pt,below:15pt)
      if people.len()>0{
        centered(people.map(a=>person(a,english:true)).join(", "),font:latin-serif,size:10.5pt)
        let enorgs=institutions(english:true)
        if exists(enorgs){centered([( #enorgs )],font:latin-serif,size:7.5pt,sticky:false)}
      }
    }
    if exists(section("abstract-en")){intro-line("Abstract: ",section("abstract-en"),english:true)}
    if meta.keywords_en_list.len()>0{intro-line("Keywords: ",meta.keywords_en_list.join("; "),english:true)}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.2pt,spacing:5.2pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  context {
    let h-front=measure(block(width:100%,front()),width:172mm).height
    let h-note=if has-note{measure(text(size:9pt,notes.join(linebreak())),width:82.26mm).height}else{0pt}
    if h-front+h-note+32pt>247mm{
      set page(..paper,columns:1)
      if has-note{footnote(numbering:_=>[],notes.join(linebreak()))}
      front()
      set page(..paper,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
      if has-note{footnote(numbering:_=>[],notes.join(linebreak()))}
    }
    if exists(section("body")){section("body")}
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
    if exists(section("appendix")){render-appendix(section("appendix"), bare:{heading(numbering:none)[附录]})}
    if not meta.is_blind and exists(section("acknowledgements")){heading(numbering:none)[致谢];section("acknowledgements")}
    if exists(section("bibliography")){
      block(width:100%,above:6pt,below:5.2pt,sticky:true,align(center,text(font:zh-strong,size:10.5pt,weight:"bold")[参考文献]))
      set par(justify:false)
      render-bib(section("bibliography"),size:10.5pt,leading:5.2pt,entry-spacing:5.2pt)
    }
  }
}
