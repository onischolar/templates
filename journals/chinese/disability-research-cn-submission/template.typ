#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let valid(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(p=>p.at("affiliation_list",default:())).flatten()
  let orgs=affiliations.map(x=>x.name).filter(valid).dedup()
  set document(title:meta.title,author:authors.map(p=>p.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let row(c,font:zh-serif,size:12pt,w:"regular",pos:left,gap:6pt,keep:false)=block(width:100%,below:gap,sticky:keep,{
    set text(font:font,size:size,weight:w)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  let names(en:false)=authors.map(p=>{
    let n=p.at("name_en",default:"")
    if en and valid(n){n}else{p.name}
    let ids=p.at("affiliation_list",default:()).map(a=>a.name).filter(x=>x in orgs).dedup()
    if orgs.len()>1 and ids.len()>0{super(ids.map(x=>str(orgs.position(y=>y==x)+1)).join(","))}
  }).join(if en{", "}else{"　"})
  let unit-row(en:false)={
    let out=()
    for (i,n) in orgs.enumerate(){
      let a=affiliations.find(u=>u.name==n and valid(u.at("name_en",default:"")))
      let s=if en{if a!=none{a.name_en}}else{n}
      if valid(s){out.push(if orgs.len()>1{[#(i+1). #s]}else{s})}
    }
    if out.len()>0{[(#out.join(if en{"; "}else{"；"}))]}
  }
  let front(en:false)={
    let font=if en{latin-serif}else{zh-serif}
    let title=if en{val("title_en")}else{meta.title}
    let subtitle=val(if en{"subtitle_en"}else{"subtitle"})
    let abstract=slot(if en{"abstract-en"}else{"abstract"})
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    if valid(title){row(title,font:font,size:if en{15pt}else{19pt},w:"bold",pos:center,gap:8pt,keep:valid(subtitle) or authors.len()>0)}
    if valid(subtitle){row([#if not en{[——]}#subtitle],font:font,size:13pt,pos:center,keep:authors.len()>0)}
    if authors.len()>0{
      row(names(en:en),font:font,pos:center,keep:valid(unit-row(en:en)))
      if valid(unit-row(en:en)){row(unit-row(en:en),font:font,size:10.5pt,pos:center,gap:9pt)}
    }
    if valid(abstract){row([#strong[#if en{[Abstract: ]}else{[摘　要：]}]#abstract],font:font)}
    if keys.len()>0{row([#strong[#if en{[Keywords: ]}else{[关键词：]}]#keys.join(if en{"; "}else{"；"})],font:font)}
  }
  let foot-info=if meta.is_blind{()}else{
    (("funding","基金项目："),("author_bio","作者简介："),("contact_address","联系方式："),("corresponding_info","通信作者：")).filter(x=>valid(val(x.first())))
  }
  let note=block(width:100%,{
    set text(size:9.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    line(length:30%,stroke:.5pt)
    for (k,l) in foot-info{[#strong[#l]#val(k)];parbreak()}
  })
  if foot-info.len()>0{context{if measure(note,width:160mm).height < 48mm{place(bottom,float:true,clearance:7pt,note)}}}
  front()
  if valid(val("title_en")) or valid(slot("abstract-en")) or meta.keywords_en_list.len()>0{front(en:true)}
  if foot-info.len()>0{context{if measure(note,width:160mm).height >= 48mm{note}}}
  let zero=val("intro_numbering")!="one"
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0 and zero{n.at(0)=n.first()-1}
    n.map(str).join(".")
  })
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set align(left)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:it=>block(width:100%,{
    if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}
    it.body
  })
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt)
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
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9.5pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if valid(slot("body")){slot("body")}
  if valid(slot("appendix")){{
      let ap-content=slot("appendix")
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
  if not meta.is_blind and valid(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if valid(slot("bibliography")){
    row([参考文献：],font:zh-strong,keep:true)
    {set par(justify:false);render-bib(slot("bibliography"),size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)}
  }
}
