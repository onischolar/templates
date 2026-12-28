#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let listed(a)=a.affiliation_list.filter(u=>u.name not in (none,""))
  let records=authors.map(listed).flatten()
  let units=records.map(u=>u.name).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ix=listed(a).map(u=>str(units.position(n=>n==u.name)+1)).dedup()
    [#name#if units.len()>1 and ix.len()>0{super(ix.join(","))}]
  })
  let unit-line(en:false)=units.enumerate().map(((i,u))=>{
    let ue=records.find(x=>x.name==u and x.at("name_en",default:"") not in (none,""))
    let name=if en{if ue==none{""}else{ue.name_en}}else{u}
    if name!=""{[#if units.len()>1{[#(i+1). ]}#name]}
  }).filter(x=>x!=none)
  let size=10.5pt
  let pitch=18.1pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1")
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let section(..n)={
    let p=n.pos()
    if p.len() < 4{p.map(str).join(".")}else{[(#p.last())]}
  }
  set heading(numbering:section)
  show heading:hd=>context{
    let n=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    let fs=if hd.level==1{14pt}else{size}
    block(width:100%,sticky:true,above:if hd.level==1{pitch}else{lead},below:lead,align(if hd.level==1{center}else{left},{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      text(font:zh-serif,size:fs,weight:if hd.level <= 3{"bold"}else{"regular"},top-edge:fs,bottom-edge:0pt,
        [#n#if n!=[]{h(.8em)}#hd.body])
    }))
  }
  let centered(c,font:zh-serif,fs:size,gap:lead,weight:"regular",sty:"normal")=block(
    width:100%,above:gap,below:gap,sticky:true,align(center,{
      set text(font:font,size:fs,weight:weight,style:sty,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:false)
      c
    }))
  let field(label,c,font:zh-serif,fs:size)=if c not in (none,"",[]){
    block(width:100%,{
      set text(font:font,size:fs,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      [#strong(label)#h(.4em)#c]
    })
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=(
    if g("article_number")!=""{[文章编号：#g("article_number")]},
    if g("received_date")!=""{[收稿日期：#g("received_date")]},
    if g("revised_date")!=""{[定稿日期：#g("revised_date")]},
  ).filter(n=>n!=none)
  if authors.len()>0{
    if g("funding")!=""{notes.push([基金项目：#g("funding")])}
    if g("author_bio")!=""{notes.push([作者简介：#g("author_bio")])}
    if g("corresponding_author")!=""{notes.push([通讯作者：#g("corresponding_author")])}
    if g("citation")!=""{notes.push([Citation: #g("citation")])}
  }
  if g("doi")!="" or g("cstr")!="" or g("classification")!="" or g("document_code")!=""{
    block(width:100%,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      (
        if g("cstr")!=""{[CSTR: #g("cstr")]},
        if g("doi")!=""{[DOI: #g("doi")]},
        if g("classification")!=""{[中图法分类号：#g("classification")]},
        if g("document_code")!=""{[文献标识码：#g("document_code")]},
      ).filter(x=>x!=none).join("；")
    })
  }
  centered([#meta.title#if notes.len()>0{footnote(numbering:n=>[],notes.join(linebreak()));counter(footnote).update(0)}],
    font:zh-serif,fs:18pt,gap:12pt)
  if g("subtitle")!=""{centered(g("subtitle"),fs:16pt,gap:8pt)}
  if authors.len()>0{
    centered(names().join("，"),font:zh-fangsong,fs:14pt,gap:8pt)
    let u=unit-line()
    if u.len()>0{centered(u.join("；"),font:zh-fangsong,fs:6.5pt,gap:8pt)}
  }
  if has("abstract"){field([摘要：],s("abstract"),fs:9pt)}
  field([关键词：],meta.keywords_list.join("；"),fs:9pt)
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en")!=""{centered(g("title_en"),font:latin-serif,fs:14pt,gap:12pt)}
    let a=names(en:true)
    if a.len()>0{centered(a.join(", "),font:latin-serif,fs:10.5pt)}
    let u=unit-line(en:true)
    if u.len()>0{centered(u.join("; "),font:latin-serif,fs:7.5pt,sty:"italic")}
    if has("abstract-en"){field([Abstract:],s("abstract-en"),font:latin-serif)}
    field([Keywords:],meta.keywords_en_list.join("; "),font:latin-serif)
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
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
  if has("appendix"){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and has("acknowledgements"){field([致谢：],s("acknowledgements"),font:zh-fangsong)}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-serif,size:10.5pt,weight:"bold")[参考文献])
    render-bib(s("bibliography"),size:7.5pt,leading:5pt,hanging-indent:16pt)
  }
}
