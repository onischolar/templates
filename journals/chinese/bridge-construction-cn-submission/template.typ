#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let tr(u)=rec.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let index(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=au.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none))
      .dedup().map(index)
    if has(n){[#n#if units.len()>1 and nums.len()>0{super(nums.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or tr(u)!=none).map(u=>
      [#if units.len()>1{[#index(u). ]}#if en{tr(u).name_en}else{u}])
    if rows.len()>0{[(#rows.join(if en{"; "}else{"；"}))]}
  }
  let row(c,size:10.5pt,pitch:15.75pt,font:zh-serif,where:left,weight:"regular",
    above:0pt,below:0pt,indent:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:indent,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:57pt,right:57pt,top:70pt,bottom:65pt),columns:2,numbering:"1",number-align:center)
  set columns(gutter:20pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:20pt,all:true),leading:5.75pt,spacing:5.75pt,justify:true)
  let front=block(width:100%,{
    let codes=(
      if has(g("article_number")){[文章编号：#g("article_number")]}else{[]},
      if has(g("doi")){[DOI: #g("doi")]}else{[]}
    ).filter(has)
    if codes.len()>0{row(codes.join(h(2em)),size:9.7pt,pitch:15.75pt)}
    row(meta.title,size:19.7pt,pitch:27pt,font:zh-strong,where:center,above:9pt,below:9pt,sticky:true)
    row(names(),font:zh-kai,size:11.2pt,pitch:18pt,where:center,below:4pt,sticky:true)
    row(addresses(),size:9.7pt,pitch:15.75pt,where:center,below:7pt,sticky:true)
    if has(s("abstract")){
      row([#text(font:zh-strong)[摘　要：]#s("abstract")],font:zh-kai,size:9.7pt,pitch:15.25pt,indent:20pt)
    }
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:9.7pt,pitch:15.25pt)
    }
    let fields=(
      if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
      if has(g("document_code")){[文献标志码：#g("document_code")]}else{[]}
    ).filter(has)
    if fields.len()>0{row(fields.join(h(2em)),size:9.7pt,pitch:15.25pt)}
    row(g("title_en"),font:latin-serif,size:14.75pt,pitch:21pt,weight:"bold",where:center,
      above:14pt,below:7pt,sticky:true)
    row(names(en:true),font:latin-serif,size:11.2pt,pitch:17pt,where:center,weight:"bold",below:4pt,sticky:true)
    row(addresses(en:true),font:latin-serif,size:8.25pt,pitch:14pt,where:center,below:7pt,sticky:true)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9.7pt,pitch:15pt)}
    if meta.keywords_en_list.len()>0{
      row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9.7pt,pitch:15pt)
    }
  })
  let notes=(
    if has(g("received")){[收稿日期：#g("received")]}else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("funding_en")){[Foundation: #g("funding_en")]}else{[]},
    if named and has(g("first_author")){[作者简介：#g("first_author")]}else{[]}
  ).filter(has)
  let notes-block=block(width:100%,{
    line(length:33%,stroke:.5pt)
    for n in notes{row(n,size:8pt,pitch:12pt)}
  })
  context{
    if oni-exceeds-page(front + notes-block,share:.9){
      set page(columns:1)
      if notes.len()>0{place(bottom,float:true,clearance:8pt,notes-block)}
      front
    }else{
      place(top,scope:"parent",float:true,clearance:12pt,front)
      if notes.len()>0{place(bottom,scope:"parent",float:true,clearance:8pt,notes-block)}
    }
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len() < 4{numbering("1.1",..n)}else{numbering("(1)",n.last())}
  })
  show heading:set text(font:zh-strong,size:10pt,weight:"regular")
  show heading.where(level:1):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:18pt,below:18pt)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:8.25pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:8.25pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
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
  if has(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],size:12pt,pitch:18pt)}
  if has(s("bibliography")){
    row([参考文献（References）],size:9.7pt,font:zh-strong,weight:"bold",above:12pt,below:6pt,sticky:true)
    render-bib(s("bibliography"),size:8.25pt,leading:5pt)
  }
  if named and has(g("author_biographies")){
    row([作者简介],size:10pt,font:zh-strong,above:10pt,sticky:true)
    row(g("author_biographies"),size:9pt,pitch:14pt)
  }
}
