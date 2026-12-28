#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],())
  let units=records.map(x=>x.name).filter(has).dedup()
  let sz=10.5pt
  let pitch=16pt
  let lead=pitch - sz
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1")
  set text(font:zh-serif,size:sz,lang:"zh",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:sz,p:pitch,font:zh-serif,weight:"regular",style:"normal",pos:left,
      above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,p - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:pos==left)
      align(pos,c)
    })
  }
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(i=>i!=none).dedup()
        [#name#if ids.len()>0 and units.len()>1{super(ids.map(i=>str(i+1)).join(","))}]
  }).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().map(((i,n))=>{
    let rec=records.find(x=>x.name==n and has(x.at("name_en",default:"")))
    let txt=if not en{n}else if rec!=none{rec.name_en}else{""}
    if has(txt){[#if units.len()>1{[#(i+1). ]}#txt]}
  }).filter(has).join(linebreak())
  row(meta.title,size:20pt,p:28pt,pos:center,weight:"bold",below:10pt,sticky:true)
  if authors.len()>0{
    row(names(),size:14pt,p:19pt,pos:center,below:5pt)
    if has(address()){row([(#address())],size:10.5pt,pos:center,below:6pt)}
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],above:5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],below:7pt)}
  if has(g("title_en")){row(g("title_en"),font:latin-serif,size:14pt,p:19pt,pos:center,weight:"bold",above:7pt,below:5pt,sticky:true)}
  if authors.len()>0 and has(names(en:true)){row(names(en:true),font:latin-serif,size:12pt,p:16pt,pos:center,below:4pt)}
  if authors.len()>0 and has(address(en:true)){row(address(en:true),font:latin-serif,size:10.5pt,pos:center,below:5pt)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,above:4pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,below:8pt)}
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{[#numbering("一",n.last())、]}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{[#n.last().]}
    else{[(#n.last())]}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  set figure(numbering:"一",gap:5pt)
  show figure:set block(above:pitch,below:pitch)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  set table(align:left+top,inset:(x:3pt,y:2pt),stroke:.5pt)
  show table:set text(size:sz)
  show table.cell:set table.cell(stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:sz)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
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
  if named{
    if has(s("acknowledgements")){row([附记：#s("acknowledgements")],above:pitch/2)}
    if has(g("funding")){row([基金项目：#g("funding")],above:pitch/2)}
    if has(g("excavation_team")){row(g("excavation_team"))}
    if has(g("author_contact")){row([作者联系方式：#g("author_contact")])}
  }
  if has(s("bibliography")){
    row([注释],size:12pt,weight:"bold",above:pitch,below:5pt,sticky:true)
    if has(g("reference_entries")) and slots.bib_entries.len()>0{
      let manual=slots.at("bib_manual",default:none)
      if has(manual){render-bib(manual,size:10.5pt,leading:5.1pt)}
      let entries=g("reference_entries").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
      for e in slots.bib_entries{
        let edit=entries.find(x=>x.first()==e.key)
        let body=if edit==none{e.body}else{text(edit.last())}
        [#block(width:100%,grid(columns:(24pt,1fr),align:left+top,
           if e.label==none{str(e.index)}else{e.label},body))#if e.target!=none{label(e.target)}]
      }
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5.1pt,hanging-indent:24pt)}
  }
}
