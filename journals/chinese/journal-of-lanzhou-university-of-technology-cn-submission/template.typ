#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let affiliation-data=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=affiliation-data.map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:26mm,bottom:16mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let field(c,fs:9pt,face:zh-serif,weight:"regular",where:left,gap:4pt,sticky:false)=block(width:100%,sticky:sticky,below:gap,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.3,spacing:fs*.3,justify:where==left)
    align(where,c)
  })
  let authorline(en:false)=people.map(a=>{
    let p=a.at("name_en",default:"")
    if en and has(p){
      let tokens=p.split(" ").filter(has)
      if a.name.contains(regex("\\p{Han}")) and tokens.len()>1{
        [#upper(tokens.first()) #tokens.slice(1).join("-")]
      }else{p}
    }else{a.name}
    let refs=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup()
    if units.len()>1 and refs.len()>0{
      super(refs.map(u=>str(units.position(x=>x==u)+1)).join(","))
    }
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"，"})
  let unitline(en:false)={
    let lists=()
    for (i,u) in units.enumerate(){
      let a=affiliation-data.find(x=>x.name==u and has(x.at("name_en",default:"")))
      let v=if en{if a!=none{a.name_en}}else{u}
      if has(v){lists.push(if units.len()>1{[#(i+1). #v]}else{v})}
    }
    lists.join(if en{"; "}else{"；"})
  }
  let first=if meta.is_blind{()}else{(("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(k=>has(val(k.first())))}
  let first-footer()=block(width:100%,{
    set text(font:zh-serif,size:8.5pt)
    set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    line(length:35%,stroke:.5pt)
    for (k,l) in first{[#strong[#l]#val(k)];parbreak()}
  })
  context{
    if first.len()>0 and measure(first-footer(),width:170mm).height < 45mm{place(bottom,float:true,clearance:6pt,first-footer())}
  }
  field(meta.title,fs:18pt,face:zh-strong,weight:"bold",where:center,gap:11pt,sticky:true)
  if people.len()>0{
    field(authorline(),fs:12pt,face:zh-kai,where:center,gap:5pt,sticky:true)
    if units.len()>0{field([（#unitline()）],where:center,gap:7pt,sticky:has(part("abstract")))}
  }
  if has(part("abstract")){field([#strong[摘　要：]#part("abstract")],fs:9.5pt,sticky:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{field([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(val("clc")) or has(val("document_code")){
    field({
      if has(val("clc")){[中图分类号：#val("clc")]}
      if has(val("document_code")){h(2em);[文献标志码：#val("document_code")]}
    },gap:8pt)
  }
  if has(val("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0{
    if has(val("title_en")){field(val("title_en"),fs:14pt,face:latin-serif,weight:"bold",where:center,sticky:true)}
    if people.len()>0{
      field(authorline(en:true),fs:11pt,face:latin-serif,where:center,sticky:true)
      let org=unitline(en:true)
      if has(org){field([(#org)],face:latin-serif,where:center,sticky:has(part("abstract-en")))}
    }
    if has(part("abstract-en")){field([#strong[Abstract: ]#part("abstract-en")],fs:9.5pt,face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{field([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,gap:8pt)}
  }
  context{if first.len()>0 and measure(first-footer(),width:170mm).height >=45mm{first-footer()}}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show heading:set align(left)
  show heading.where(body:[引言]):set heading(numbering:none)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:8pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(part("body")){part("body")}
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
    field([参考文献：],fs:10.5pt,face:zh-strong,weight:"bold",sticky:true)
    render-bib(part("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)
  }
}
