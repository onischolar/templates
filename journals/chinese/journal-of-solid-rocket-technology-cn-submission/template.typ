#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let sl(k)=slots.at(k,default:none)
  let ok(c)=c not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(ok).dedup()
  let en-unit(name)={
    let u=raw.find(x=>x.name==name and ok(x.at("name_en",default:"")))
    if u!=none{u.name_en}
  }
  let byline(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let nums=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#name#if units.len()>1 and nums.len()>0{super(nums.join(","))}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let header()=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt)
    align(center,[固体火箭技术])
    line(length:100%,stroke:.75pt)
  })
  let footer()=context{
    let right-side=calc.odd(counter(page).get().first())
    align(if right-side{right}else{left},text(font:latin-serif,size:9pt,counter(page).display("1")))
  }
  let frame=(paper:"a4",margin:(top:25mm,bottom:14mm,left:20mm,right:20mm),header:header(),header-ascent:4mm,footer:footer(),footer-descent:2mm)
  set page(..frame,columns:2)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  set columns(gutter:5.55mm)
  let row(c,size:9pt,font:zh-serif,pitch:18pt,at:left,weight:"regular",indent:0pt,after:3pt)=block(width:100%,above:0pt,below:after,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(leading:pitch - size,spacing:pitch - size,first-line-indent:indent,justify:at==left)
    align(at,c)
  })
  let front()={
    row(meta.title,size:22pt,font:zh-sans,pitch:27pt,at:center,after:5pt)
    if ok(get("subtitle")){row([——#get("subtitle")],size:16pt,font:zh-sans,pitch:21pt,at:center)}
    if authors.len()>0{row(authors.map(a=>byline(a)).join("，"),size:14pt,pitch:19pt,at:center)}
    for (i,u) in units.enumerate(){
      row([#if units.len()>1{[#(i+1). ]}（#u）],at:center)
    }
    if ok(sl("abstract")){row([#text(font:zh-strong)[摘要：]#sl("abstract")],indent:2em)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],indent:2em)}
    let info=()
    if ok(get("clc")){info.push([#text(font:zh-strong)[中图分类号：]#get("clc")])}
    if ok(get("document_code")){info.push([#text(font:zh-strong)[文献标识码：]#get("document_code")])}
    if ok(get("article_number")){info.push([#text(font:zh-strong)[文章编号：]#get("article_number")])}
    if info.len()>0{row(info.join(h(1em)),indent:2em)}
    if ok(get("doi")){row([#text(font:zh-strong)[DOI：]#get("doi")],indent:2em)}
    if ok(get("title_en")){row(get("title_en"),font:latin-sans,size:15pt,pitch:20pt,at:center,after:5pt)}
    let en-authors=authors.filter(a=>ok(a.at("name_en",default:"")))
    if en-authors.len()>0{row(en-authors.map(a=>byline(a,en:true)).join(", "),size:10.5pt,font:latin-serif,at:center)}
    for (i,u) in units.enumerate(){
      if ok(en-unit(u)){row([#if units.len()>1{[#(i+1). ]}#en-unit(u)],font:latin-serif,at:center)}
    }
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],font:latin-serif,indent:2em)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,indent:2em)}
  }
  let notes=()
  if named{
    for (k,l) in (("received_date","收稿日期"),("revised_date","修回日期"),("funding","基金项目"),("author_bio","作者简介"),("corresponding_info","通信作者")){
      if ok(get(k)){notes.push([#text(font:zh-strong)[#l：]#get(k)])}
    }
  }
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if get("intro_heading",d:"yes")=="yes"{numbering("1.1.1",a.first()-1,..a.slice(1))}
    else{numbering("1.1.1",..a)}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:7.5pt)
  show heading:set block(above:7.5pt,below:7.5pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:7.5pt,below:7.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set figure.caption(separator:h(.5em))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  context{
    let width=170mm
    let whole=block(width:100%,front())
    let note-body=block(width:100%,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      notes.join(linebreak())
    })
    let too-long=measure(whole,width:width).height+measure(note-body,width:width).height+35pt>242mm
    if too-long{
      set page(..frame,columns:1)
      if notes.len()>0{footnote(numbering:_=>[],note-body)}
      front()
    }else{
      place(top,scope:"parent",float:true,clearance:12pt,whole)
      if notes.len()>0{footnote(numbering:_=>[],note-body)}
    }
    show: oni-caption-en-above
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
    if ok(sl("bibliography")){
      heading(numbering:none)[参考文献：]
      render-bib(sl("bibliography"),size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)
    }
  }
}
