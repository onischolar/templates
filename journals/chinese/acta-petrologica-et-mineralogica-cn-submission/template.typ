#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(page,last)=>if page==0{none}else{
    block(width:100%,above:0pt,below:4pt,align(right,{
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      let n=counter(figure.where(kind:table)).display()
      [续表 #n#text("-")#page]
      linebreak()
      text(font:latin-serif)[Continued Table #n#text("-")#page]
    }))
  })
  let present(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(body,face:zh-serif,fs:11pt,weight:"regular",where:left,gap:5.5pt,sticky:false)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:where==left)
    align(where,body)
  })
  let name(a,en:false)={
    let n=a.at("name_en",default:"")
    if en and present(n){n}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if ids.len()>0 and units.len()>1{super(ids.map(n=>str(units.position(u=>u==n)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }
  let orgs(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let e=raw.find(u=>u.name==n and present(u.at("name_en",default:"")))
      let v=if en{if e!=none{e.name_en}}else{n}
      if present(v){out.push(if units.len()>1{[#(i+1). #v]}else{v})}
    }
    out.join(if en{"; "}else{"；"})
  }
  if present(val("doi")){row([DOI: #val("doi")],face:latin-serif,fs:10pt,where:right)}
  row(meta.title,face:zh-strong,fs:18pt,weight:"bold",where:center,gap:10pt,sticky:true)
  if present(val("subtitle")){row([——#val("subtitle")],fs:14pt,where:center,gap:10pt,sticky:true)}
  if authors.len()>0{
    row(authors.map(a=>name(a)).join("，"),fs:12pt,where:center,sticky:true)
    if units.len()>0{row([（#orgs()）],fs:10.5pt,where:center,gap:8pt)}
  }
  if present(sect("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要：]#sect("abstract")])}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  for (k,l) in (("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")){
    if present(val(k)){codes.push([#strong(l)#val(k)])}
  }
  if codes.len()>0{row(codes.join(h(1em)),fs:10pt,gap:9pt)}
  if present(val("title_en")){
    row(val("title_en"),face:latin-serif,fs:15pt,weight:"bold",where:center,gap:8pt,sticky:true)
    if present(val("subtitle_en")){row(val("subtitle_en"),face:latin-serif,fs:13pt,where:center,sticky:true)}
    if authors.len()>0{
      row(authors.map(a=>name(a,en:true)).join(", "),face:latin-serif,fs:11pt,where:center)
      let u=orgs(en:true)
      if present(u){row([( #u )],face:latin-serif,fs:10.5pt,where:center,gap:8pt)}
    }
  }
  if present(sect("abstract-en")){row([#strong[Abstract: ]#sect("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  if not meta.is_blind and present(val("funding_en")){row([#strong[Fund support: ]#val("funding_en")],face:latin-serif)}
  if not meta.is_blind{
    let notes=()
    for (k,l) in (("received_date","收稿日期："),("revision_date","修回日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通讯地址：")){
      if present(val(k)){notes.push([#text(font:zh-strong,weight:"bold",l)#val(k)])}
    }
    if notes.len()>0{
      place(bottom,float:true,clearance:6pt,block(width:100%,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
        line(length:35%,stroke:.5pt)
        for note in notes{note;parbreak()}
      }))
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set align(left)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if present(sect("body")){sect("body")}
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
  if present(sect("appendix")){render-appendix(sect("appendix"), bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
  if present(sect("bibliography")){
    row([References],face:zh-strong,fs:12pt,weight:"bold",sticky:true)
    set par(justify:false)
    render-bib(sect("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
}
