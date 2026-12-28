#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let affiliations=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names=affiliations.map(a=>a.name).filter(has).dedup()
  let geo=(paper:"a4",margin:(x:21mm,top:25mm,bottom:19mm),numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(..geo,columns:2)
  set columns(gutter:5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.15pt,spacing:4.15pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let field(c,size:9pt,face:zh-serif,weight:"regular",where:left,gap:4pt,sticky:false,style:"normal")=block(width:100%,below:gap,sticky:sticky,{
    set text(font:face,size:size,weight:weight,style:style)
    set par(first-line-indent:0pt,leading:if size==9pt{5.65pt}else{size*.3},spacing:3pt,justify:where==left)
    align(where,c)
  })
  let names(en:false)=people.map(a=>{
    let tr=a.at("name_en",default:"")
    if en and has(tr){
      let p=tr.split(" ").filter(has)
      if a.name.contains(regex("\\p{Han}")) and p.len()>1{[#upper(p.first()) #p.slice(1).join("")]}else{tr}
    }else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in unit-names).dedup()
    if unit-names.len()>1 and ids.len()>0{super(ids.map(n=>str(unit-names.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"，"})
  let orgs(en:false)={
    let u=()
    for (i,n) in unit-names.enumerate(){
      let a=affiliations.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let name=if en{if a!=none{a.name_en}}else{n}
      if has(name){u.push(if unit-names.len()>1{[#(i+1). #name]}else{name})}
    }
    u.join(if en{"; "}else{"；"})
  }
  let front()={
    field(meta.title,size:17pt,face:zh-strong,where:center,gap:11pt,sticky:true)
    if people.len()>0{
      field(names(),size:10.5pt,face:zh-kai,where:center,gap:4pt,sticky:true)
      if unit-names.len()>0{field([（#orgs()）],size:8pt,where:center,gap:7pt,sticky:has(part("abstract")))}
    }
    if has(part("abstract")){field([#text(font:zh-strong)[摘要：]#part("abstract")],face:zh-fangsong,sticky:meta.keywords_list.len()>0)}
    if meta.keywords_list.len()>0{field([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],face:zh-fangsong)}
    if has(val("clc")) or has(val("document_code")) or has(val("article_number")){
      field({
        if has(val("clc")){[#text(font:zh-strong)[中图分类号：]#val("clc")]}
        if has(val("document_code")){h(1em);[#text(font:zh-strong)[文献标志码：]#val("document_code")]}
        if has(val("article_number")){h(1em);[#text(font:zh-strong)[文章编号：]#val("article_number")]}
      },gap:8pt)
    }
    if has(val("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0{
      if has(val("title_en")){field(val("title_en"),size:12pt,face:latin-sans,where:center,gap:8pt,sticky:true)}
      if people.len()>0{
        field(names(en:true),size:10pt,face:latin-serif,where:center,gap:4pt,sticky:true)
        let tr=orgs(en:true)
        if has(tr){field([(#tr)],size:8.5pt,face:latin-serif,style:"italic",where:center,gap:8pt,sticky:has(part("abstract-en")))}
      }
      if has(part("abstract-en")){field([#text(font:latin-sans)[Abstract: ]#part("abstract-en")],face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
      if meta.keywords_en_list.len()>0{field([#text(font:latin-sans)[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,gap:6pt)}
    }
  }
  let labels=if meta.is_blind{()}else{(("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(p=>has(val(p.first())))}
  let metadata-notes()=block(width:100%,{
    set text(font:zh-serif,size:7.5pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    line(length:80%,stroke:.5pt)
    for (k,l) in labels{[#strong[#l]#val(k)];parbreak()}
  })
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:4.15pt,spacing:4.15pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:set align(left)
  show heading.where(body:[引言]):set heading(numbering:none)
  show heading.where(body:[引言]):it=>[]
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:7.5pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  context{
    let body=part("body")
    let fh=measure(block(width:100%,front()),width:168mm).height
    let nh=if labels.len()>0{measure(metadata-notes(),width:82mm).height}else{0pt}
    if not has(body) or fh + nh + 50pt > 253mm{
      set page(..geo,columns:1)
      if labels.len()>0 and nh < 45mm{place(bottom,float:true,clearance:6pt,metadata-notes())}
      front()
      if nh >= 45mm{metadata-notes()}
      if has(body){set page(..geo,columns:2);body}
    }else{
      place(top,scope:"parent",float:true,clearance:7pt,block(width:100%,front()))
      if labels.len()>0{place(bottom,float:true,clearance:6pt,metadata-notes())}
      body
    }
    if has(part("appendix")){{
      let ap-content=part("appendix")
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
    if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
    if has(part("bibliography")){
      field([参考文献：],size:10.5pt,face:zh-strong,weight:"bold",sticky:true)
      set par(justify:false)
      render-bib(part("bibliography"),size:9pt,leading:5.65pt,entry-spacing:5.65pt)
    }
  }
}
