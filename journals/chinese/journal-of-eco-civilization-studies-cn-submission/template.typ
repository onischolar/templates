#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  show:oni-academic-defaults.with(continued:(page,last)=>if page==0{none}else{block(width:100%,sticky:true,below:4pt,align(right,text(font:zh-strong,size:10pt,[续表])))})
  set footnote(numbering: page-footnotes("①"))
  let ok(x)=x not in (none,"",[],[ ])
  let value(k)=meta.at(k,default:"")
  let section(k)=slots.at(k,default:none)
  let private=meta.is_blind
  let people=if private{()}else{meta.authors}
  let affiliations=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let organizations=affiliations.map(a=>a.name).filter(ok).dedup()
  let theory=value("style") in ("gb-t-7714-2015-note","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%8C%E6%A0%87%E6%B3%A8%E9%A1%B5%E7%A0%81%EF%BC%89/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%8C%E6%A0%87%E6%B3%A8%E9%A1%B5%E7%A0%81%EF%BC%89.csl")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:25.4mm,right:25.4mm,top:25.4mm,bottom:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  set footnote.entry(separator:line(length:33%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let line-row(c,font:zh-serif,size:12pt,weight:"regular",where:left,gap:6pt,hold:false)=block(width:100%,below:gap,sticky:hold,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  let en-units=organizations.map(n=>{
    let a=affiliations.find(u=>u.name==n and ok(u.at("name_en",default:"")))
    if a!=none{a.name_en}
  }).filter(ok)
  let fields=(("funding","基金项目："),("author_bio","作者简介："),("contact_address","联系方式："),("corresponding_info","通信作者："),("author_contributions","作者分工："))
  if value("output_part")=="author-page"{
    line-row([作者信息页],font:zh-strong,size:18pt,where:center,hold:true)
    line-row([#strong[题名：]#meta.title])
    if ok(value("title_en")){line-row([#strong[英文题名：]#value("title_en")])}
    for (i,a) in people.enumerate(){
      line-row([#strong[#(i+1). #a.name]#if a.at("corresponding",default:false){[（通信作者）]}],hold:true)
      if ok(a.at("name_en",default:"")){line-row([英文姓名：#a.name_en])}
      for u in a.at("affiliation_list",default:()){
        if ok(u.name){line-row([工作单位：#u.name])}
        if ok(u.at("name_en",default:"")){line-row([英文单位：#u.name_en])}
      }
      if ok(a.at("email",default:"")){line-row([电子邮箱：#a.email])}
    }
    for (k,l) in fields{if ok(value(k)){line-row([#strong(l)#value(k)])}}
  }else{
    line-row(meta.title,font:zh-serif,size:24pt,weight:"bold",where:center,gap:14pt,hold:people.len()>0)
    if people.len()>0{
      line-row(people.map(a=>a.name).join("　"),font:zh-kai,size:15pt,where:center,gap:12pt)
      if organizations.len()>0{line-row(organizations.join("；"),font:zh-kai,size:10.5pt,where:center)}
    }
    if ok(section("abstract")) or meta.keywords_list.len()>0 or ok(value("clc")) or ok(value("document_code")){
      block(width:100%,inset:(left:9mm,right:9mm),below:10pt,{
        if ok(section("abstract")){line-row([#text(font:zh-strong)[摘　要：]#section("abstract")],font:zh-fangsong,size:12pt)}
        if meta.keywords_list.len()>0{line-row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("　")],font:zh-fangsong,size:12pt)}
        let codes=()
        if ok(value("clc")){codes.push([#text(font:zh-strong)[［中图分类号］]#value("clc")])}
        if ok(value("document_code")){codes.push([#text(font:zh-strong)[［文献标识码］]#value("document_code")])}
        if codes.len()>0{line-row(codes.join(h(1em)),size:10.5pt)}
      })
    }
    if not private{
      let details=fields.filter(x=>ok(value(x.first())))
      if details.len()>0{
        let note=block(width:100%,{
          line(length:36%,stroke:.5pt)
          for (k,l) in details{line-row([#strong[#l]#value(k)],size:9pt,gap:3pt)}
        })
        context{if measure(note,width:159mm).height < 55mm{place(bottom,float:true,clearance:8pt,note)}else{note}}
      }
    }
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()>0{
        let v=n.last()
        if n.len()==1{numbering("一、",v)}
        else if n.len()==2{[（#numbering("一",v)）]}
        else if n.len()==3{[#v.]}
        else{[(#v)]}
      }
    })
    show heading:set text(font:zh-strong,size:12pt)
    show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    show heading:set block(above:8pt,below:6pt,sticky:true)
    show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"bold")
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set block(inset:(left:2em))
    show heading.where(level:3):set text(font:zh-serif,weight:"regular")
    show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
    set figure(numbering:"1")
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
    set figure.caption(separator:h(1em))
    show figure.caption:set text(font:zh-strong,size:10pt)
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    show:oni-figures.with(layout:p=>{
      p.words
      if p.kind==table{
        block(width:100%,sticky:true,below:7pt,align(center,p.captions))
        align(center,p.body)
      }else{
        align(center,p.body)
        align(center,p.captions)
      }
      if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
      p.footnotes
    })
    set math.equation(numbering:"(1)",number-align:end)
    if ok(section("body")){section("body")}
    if ok(section("appendix")){{
      let ap-content=section("appendix")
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
    if not private and ok(section("acknowledgements")){heading(numbering:none)[致谢];section("acknowledgements")}
    if theory{
      if ok(section("bib_manual")){line-row([参考文献],font:zh-strong,hold:true);section("bib_manual")}
    }else if ok(section("bibliography")){
      line-row([参考文献],font:zh-strong,hold:true)
      {set par(justify:false);render-bib(section("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}
    }
    if ok(value("title_en")) or ok(section("abstract-en")) or meta.keywords_en_list.len()>0 or people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
      if ok(value("title_en")){line-row(value("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,hold:true)}
      if people.len()>0{
        if people.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line-row(people.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "),font:latin-serif,size:11pt,where:center)}
        if en-units.len()>0{line-row([(#en-units.join("; "))],font:latin-serif,size:10.5pt,where:center)}
      }
      if ok(section("abstract-en")){line-row([#strong[Abstract: ]#section("abstract-en")],font:latin-serif,size:11pt)}
      if meta.keywords_en_list.len()>0{line-row([#strong[Key Words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
    }
  }
}
