#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let geo=(paper:"a4",margin:(x:64pt,y:72pt))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..geo,columns:2,numbering:"1",number-align:center+bottom,footer-descent:25%)
  set columns(gutter:16pt)
  set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.1pt,spacing:5.1pt)
  let row(c,fs:10.5pt,pitch:15.6pt,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  let front={
    row(meta.title,fs:17pt,pitch:23pt,font:zh-strong,weight:"bold",where:center)
    if has(g("title_en")){
      row(g("title_en"),font:latin-serif,fs:14pt,pitch:19pt,weight:"bold",where:center)
    }
    block(inset:(x:17pt),{
      if has(s("abstract")){row([#strong[摘 要：]#s("abstract")],font:zh-kai,fs:9pt,pitch:13.5pt)}
      if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],font:zh-kai,fs:9pt,pitch:13.5pt)}
      if has(g("classification")) or has(g("document_code")){
        row([#if has(g("classification")){[#strong[中图分类号：]#g("classification")]}
          #if has(g("document_code")){h(1em);[#strong[文献标识码：]#g("document_code")]}],
          fs:9pt,pitch:13.5pt)
      }
      if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,fs:9pt,pitch:13.5pt)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,fs:9pt,pitch:13.5pt)}
    })
  }
  context{
    if measure(front,width:467.3pt).height>645pt{set page(..geo,columns:1);front;pagebreak(weak:true)}
    else{place(top,scope:"parent",float:true,clearance:8pt,front)}
  }
  set heading(numbering:(..n)=>[#numbering(if n.pos().len()==1{"1."}else{"1.1.1"},..n.pos())#h(.6em)],
    supplement:none)
  show heading:set text(size:10.5pt,font:zh-strong,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,weight:"bold")
  show heading.where(level:3):set text(font:zh-kai,weight:"regular")
  show heading:set block(sticky:true,above:5.1pt,below:5.1pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-fangsong,size:8.8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(stroke:.45pt,inset:(x:2.5pt,y:2.5pt),align:center+top)
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:9pt,font:zh-strong,weight:"bold"))
    set text(size:7.5pt)
    set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
    render-bib(slots.at("bib_manual",default:none),size:7.5pt,leading:3.8pt)
    if slots.bib_entries.len()>0{
      let rank(e)=if e.lang=="zh"{1}else{0}
      let order=g("reference_order").split(" ").filter(has)
      let numbered=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%A4%96%E8%AF%AD%E6%95%99%E5%AD%A6%E4%B8%8E%E7%A0%94%E7%A9%B6/%E5%A4%96%E8%AF%AD%E6%95%99%E5%AD%A6%E4%B8%8E%E7%A0%94%E7%A9%B6.csl") and slots.bib_entries.any(e=>e.label!=none)
      let ordered=if numbered {slots.bib_entries}else{slots.bib_entries.sorted(key:e=>{
        let i=order.position(x=>x==e.key)
        (rank(e),if i==none{order.len()+e.order}else{i})
      })}
      let ov=(:)
      for ln in g("reference_override").split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{ov.insert(parts.first(),parts.slice(1).join("="))}
      }
      let entries=ordered.enumerate().map(((i,e))=>{
        e.insert("body",ov.at(e.key,default:e.body))
        if not numbered {e.insert("label",text("["+str(i+1)+"]"))}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:7.5pt,leading:3.8pt)
    }
  }
  if named and (authors.len()>0 or ("funding","author_bio","contact").any(k=>has(g(k)))) {
    set page(..geo,columns:1,numbering:"1",number-align:center+bottom,footer-descent:25%)
    row([作者资料],fs:16pt,pitch:23pt,font:zh-strong,weight:"bold",where:center)
    row(meta.title,fs:14pt,pitch:20pt)
    for a in authors{
      row([#strong[姓名：]#a.name#if has(a.at("name_en",default:none)){[（#a.name_en）]}],fs:12pt,pitch:18pt)
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0{row([#strong[单位：]#units.join("；")])}
      let eus=a.affiliation_list.map(u=>u.at("name_en",default:none)).filter(has).dedup()
      if eus.len()>0{row([#strong[Affiliation:] #eus.join("; ")],font:latin-serif)}
      if has(a.at("email",default:none)){row([#strong[Email:] #a.email],font:latin-serif)}
    }
    for (k,l) in (("author_bio","作者简介："),("funding","基金项目："),("contact","联系方式：")){
      if has(g(k)){row([#strong(l)#g(k)])}
    }
    if has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  }
}
