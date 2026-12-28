#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let unit-records=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=unit-records.dedup(key:u=>u.name)
  let english-unit(n)=unit-records.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    let nm=if en{a.name_en}else{a.name}
    let cn=not en and nm.clusters().len()==2 and nm.clusters().all(x=>regex("^[\\p{Han}]$") in x)
    [#if cn{nm.clusters().map(x=>text(x)).join(h(1em))}else{nm}#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or english-unit(u.name)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}#if en{english-unit(u.name).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let row(c,size:10.5pt,font:zh-serif,pos:left,bold:false,above:2pt,below:2pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,15.6pt-size),spacing:5.1pt,justify:pos==left)
    align(pos,c)
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),columns:2,numbering:"1",number-align:center+bottom,footer-descent:16pt)
  set columns(gutter:21.25pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:12.9pt,justify:true)
  set footnote.entry(separator:line(length:35mm,stroke:.4pt),clearance:10pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#a.name，E-mail：#a.email])
  let notes=if named{(
    if has(g("funding")){[项目基金：#g("funding")]}else{none},
    if has(g("author_bio")){[作者简介：#g("author_bio")]}else{none},
    if has(g("corresponding_details")){[通讯作者：#g("corresponding_details")]}
    else if corr.len()>0{[通讯作者：#corr.join([；])]}else{none},
  ).filter(has)}else{()}
  let front={
    row(meta.title,size:22pt,font:zh-strong,pos:center,bold:true,above:4pt,below:10pt)
    if authors.len()>0{row(names(),size:14pt,font:zh-fangsong,pos:center,below:7pt)}
    if units.len()>0{row([（#addresses()）],size:9pt,font:zh-fangsong,pos:center,below:10pt)}
    if has(s("abstract")){row([#text(font:zh-strong)[摘要：]#s("abstract")],size:9pt,font:zh-fangsong)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt,font:zh-fangsong)}
    if has(g("classification")) or has(g("document_code")) or has(g("doi")){
      row([
        #if has(g("classification")){[中图分类号：#g("classification")　]}
        #if has(g("document_code")){[文献标志码：#g("document_code")　]}
        #if has(g("doi")){[DOI：#g("doi")]}
      ],size:9pt)
    }
    if has(g("title_en")){row(g("title_en"),size:12pt,font:latin-sans,pos:center,bold:true,above:9pt,below:6pt)}
    if authors.any(a=>has(a.at("name_en",default:""))){row(names(en:true),size:10.5pt,font:latin-serif,pos:center)}
    if units.any(u=>english-unit(u.name)!=none){row([(#addresses(en:true))],size:10.5pt,font:latin-serif,pos:center,below:8pt)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],size:10.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif)}
  }
  place(top,scope:"parent",float:true,clearance:9pt,front)
  if notes.len()>0{footnote(numbering:_=>"",notes.join(linebreak()));counter(footnote).update(0)}
  set heading(numbering:(..n)=>{
    let p=n.pos()
    if p.len()<=3{p.map(str).join(".")}else{str(p.last())+"）"}
  })
  show heading:set block(sticky:true,above:12.9pt,below:5.1pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading.where(level:1):set text(font:zh-strong,size:12pt)
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt)
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt)
  set figure(gap:4pt,numbering:"1")
  show figure:set block(above:7.8pt,below:7.8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:2pt,y:2pt))
  show table:set text(font:zh-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:end)
  if has(s("body")){
    let content-body=s("body")
    let first=true
    for item in content-body.at("children",default:(content-body,)){
      if item.func()==heading and item.depth==1{
        if first and item.body in ([引言],[前言]){
          set heading(numbering:none)
          show heading:it=>[0 #it.body]
          item
        }else{item}
        first=false
      }else{item}
    }
  }
  if has(s("appendix")){{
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
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")){
    row([参考文献],font:zh-strong,pos:center,above:10pt,below:5.1pt)
    render-bib(s("bibliography"),size:10.5pt,leading:3.5pt,hanging-indent:15.75pt)
  }
}
