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
    if name!=""{[#if units.len()>1{[#(i+1).]}#name]}
  }).filter(x=>x!=none)
  let size=8.83pt
  let pitch=13.65pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:23.7mm,top:25mm,bottom:25mm),columns:2,numbering:"1",
    footer:context align(if calc.odd(here().page()){right}else{left},
      text(size:10.5pt,str(counter(page).get().first()))))
  set columns(gutter:18.2pt)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading:hd=>context{
    let n=if hd.numbering==none{[]}else{
      let counts=counter(heading).at(hd.location())
      let heads=query(heading.where(level:1)).filter(h=>h.numbering!=none)
      if hd.numbering=="1.1" and counts.len()>0 and heads.len()>0 and heads.first().body in ([引言],[引 言],[引　言]){
        counts.at(0)=calc.max(0,counts.first()-1)
      }
      numbering(hd.numbering,..counts)
    }
    block(width:100%,sticky:true,above:if hd.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      text(font:if hd.level==1{zh-serif}else{zh-sans},size:if hd.level==1{13.7pt}else{size},[#n#h(.8em)#hd.body])
    })
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:7.76pt,top-edge:7.76pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt)
  let full(c,font:zh-serif,size:size,weight:"regular",where:center,gap:lead)=block(
    width:100%,above:gap,below:gap,align(where,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:where==left)
      c
    })
  )
  let notes=if meta.is_blind{()}else{(
    if g("funding")!=""{[基金项目：#g("funding")]},
    if g("author_bio")!=""{[作者简介：#g("author_bio")]},
    if g("corresponding_author")!=""{[通信作者：#g("corresponding_author")]},
  ).filter(n=>n!=none)}
  let front={
    full(meta.title,font:zh-sans,size:19.7pt,weight:"regular",gap:16pt)
    if authors.len()>0{
      full(names().join("，"),font:zh-kai,size:13.7pt,gap:10pt)
      let u=unit-line()
      if u.len()>0{full([（#u.join("；"+linebreak())）],font:zh-kai,size:10.3pt)}
    }
    block(width:100%,above:pitch,{
      pad(x:21pt,{
        set text(font:zh-kai,size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:4.82pt,spacing:4.82pt,justify:true)
        if has("abstract"){[#text(font:zh-sans)[摘要：] #s("abstract")];parbreak()}
        if meta.keywords_list.len()>0{[#text(font:zh-sans)[关键词：] #meta.keywords_list.join("；")];parbreak()}
        if g("classification")!="" or g("document_code")!=""{
          if g("classification")!=""{[#text(font:zh-sans)[中图分类号：] #g("classification")]};h(1em)
          if g("document_code")!=""{[#text(font:zh-sans)[文献标识码：] #g("document_code")]};parbreak()
        }
      })
    })
  }
  place(top,scope:"parent",float:true,clearance:pitch,front)
  if notes.len()>0{
    footnote(numbering:n=>[],notes.join(linebreak()))
    counter(footnote).update(0)
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table.cell:set text(size:7.76pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("appendix"){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if not meta.is_blind and has("acknowledgements"){full([致谢：#s("acknowledgements")],where:left)}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:8.83pt)[参考文献：])
    render-bib(s("bibliography"),size:7.76pt,leading:4.14pt,hanging-indent:2.5em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    set page(columns:1)
    if g("title_en")!=""{full(g("title_en"),font:latin-serif,size:11.84pt,weight:"bold",gap:pitch)}
    if authors.len()>0{
      let n=names(en:true)
      if n.len()>0{full(n.join(", "),font:latin-serif,size:10.29pt)}
      let u=unit-line(en:true)
      if u.len()>0{full([(#u.join(";"+linebreak()))],font:latin-serif,size:8.83pt)}
    }
    set text(font:latin-serif,size:size,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has("abstract-en"){[#strong[Abstract: ]#s("abstract-en")];parbreak()}
    if meta.keywords_en_list.len()>0{[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
  }
}
