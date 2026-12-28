#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let sl(k)=slots.at(k,default:none)
  let ok(c)=c not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(ok).dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,fs:11pt,font:zh-serif,weight:"regular",where:left,pitch:17pt,after:6pt,sticky:false)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(leading:pitch - fs,spacing:pitch - fs,first-line-indent:0pt,justify:where==left)
    align(where,c)
  })
  let byline(a,en:false)={
    let nm=if en{a.at("name_en",default:"")}else{a.name}
    let indices=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    [#nm#if units.len()>1 and indices.len()>0{super(indices.join(","))}]
  }
  row(meta.title,fs:18pt,font:zh-strong,weight:"bold",where:center,pitch:24pt,after:10pt)
  if au.len()>0{row(au.map(a=>byline(a)).join("，"),fs:12pt,pitch:18pt,where:center)}
  for (i,n) in units.enumerate(){
    row([#if units.len()>1{[#(i+1). ]}（#n）],where:center)
  }
  if ok(sl("abstract")){row([#strong[摘要：]#sl("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if named{
    if ok(get("funding")){row([#strong[基金项目：]#get("funding")],fs:10.5pt,pitch:16pt)}
    if ok(get("author_bio")){row([#strong[作者简介：]#get("author_bio")],fs:10.5pt,pitch:16pt)}
    if ok(get("contact")){row([#strong[联系方式：]#get("contact")],fs:10.5pt,pitch:16pt)}
  }
  v(10pt)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    let level=a.len()
    let n=a.last()
    if level==1{numbering("一、",n)}
    else if level==2{numbering("（一）",n)}
    else if level==3{numbering("1．",n)}
    else if level==4{numbering("(1)",n)}
    else{numbering("1.1",..a)}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  set figure.caption(separator:h(.5em))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  sl("body")
  if named and ok(sl("acknowledgements")){heading(numbering:none)[致谢];sl("acknowledgements")}
  if ok(sl("appendix")){{
      let ap-content=sl("appendix")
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
  let entries=slots.at("bib_entries",default:())
  let manual=sl("bib_manual")
  if entries.len()>0 or ok(manual){
    heading(numbering:none)[参考文献]
    // Within each officially required language group the engine's precomputed author/year order is retained.
    let group(e)=("zh","ja","en","ru").position(x=>x==e.at("lang",default:"en"))
    let sorted=entries.sorted(key:e=>{
      let rank=group(e)
      (if rank==none{4}else{rank},e.at("order",default:e.index))
    })
    if ok(manual){render-bib(manual,size:10.5pt,leading:5.5pt)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(mode:"hanging",entries:slots.bib_entries),size:10.5pt,leading:5.5pt)
    }else{
      render-bib(oni-bib-default(mode:"hanging",entries:sorted),size:10.5pt,leading:5.5pt)
    }
  }
  if ok(get("title_en")){row(get("title_en"),font:latin-serif,fs:15pt,pitch:21pt,weight:"bold",where:center,sticky:true)}
  let en=au.filter(a=>ok(a.at("name_en",default:"")))
  if en.len()>0{row(en.map(a=>byline(a,en:true)).join(", "),font:latin-serif,fs:12pt,pitch:18pt,where:center,sticky:true)}
  for (i,n) in units.enumerate(){
    let u=raw.find(x=>x.name==n and ok(x.at("name_en",default:"")))
    if u!=none{row([#if units.len()>1{[#(i+1). ]}#u.name_en],font:latin-serif,where:center,sticky:true)}
  }
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
