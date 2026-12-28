#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let filled(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let section(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(a=>a.name).filter(filled).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,top:28mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let line(c,font:zh-serif,sz:10.5pt,w:"regular",pos:left,after:10pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:sz,weight:w)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:pos==left)
    align(pos,c)
  })
  let names(en:false)=authors.map(a=>{
    let e=a.at("name_en",default:"")
    if en and filled(e){e}else{a.name}
    let own=a.at("affiliation_list",default:()).map(o=>o.name).filter(n=>n in units).dedup()
    if units.len()>1 and own.len()>0{super(own.map(n=>str(units.position(x=>x==n)+1)).join(","))}
  }).join(if en{", "}else{"　"})
  let unit-list(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let u=affiliations.find(a=>a.name==n and filled(a.at("name_en",default:"")))
      let v=if en{if u!=none{u.name_en}}else{n}
      if filled(v){out.push(if units.len()>1{[#(i+1). #v]}else{v})}
    }
    if out.len()>0{[(#out.join(if en{"; "}else{"；"}))]}
  }
  let metadata=if meta.is_blind{()}else{
    (("date_received","投稿日期："),("funding","基金项目："),("author_bio","作者简介："),("contact_address","样刊收件信息："),("corresponding_info","通信作者：")).filter(x=>filled(field(x.first())))
  }
  let first-note=block(width:100%,{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    std.line(length:30%,stroke:.5pt)
    for (k,label) in metadata{[#strong[#label]#field(k)];parbreak()}
  })
  if metadata.len()>0{context{if measure(first-note,width:146mm).height < 47mm{place(bottom,float:true,clearance:7pt,first-note)}}}
  if filled(field("column")){line([【#field("column")】],sz:9pt,after:6pt)}
  if filled(meta.title){line(meta.title,sz:22pt,pos:center,after:11pt,keep:filled(field("subtitle")) or authors.len()>0)}
  if filled(field("subtitle")){line([——#field("subtitle")],sz:15pt,pos:center,keep:authors.len()>0)}
  if authors.len()>0{
    line(names(),pos:center,keep:filled(unit-list()))
    if filled(unit-list()){line(unit-list(),pos:center)}
  }
  if filled(section("abstract")){line([#strong[摘要：]#section("abstract")])}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")])}
  if filled(field("clc")){line([#strong[中图分类号：]#field("clc")])}
  if filled(field("title_en")) or filled(section("abstract-en")) or meta.keywords_en_list.len()>0{
    if filled(field("title_en")){line(field("title_en"),font:latin-serif,sz:15pt,w:"bold",pos:center,keep:authors.len()>0)}
    if filled(field("subtitle_en")){line(field("subtitle_en"),font:latin-serif,sz:12pt,pos:center)}
    if authors.len()>0{
      line(names(en:true),font:latin-serif,pos:center,keep:filled(unit-list(en:true)))
      if filled(unit-list(en:true)){line(unit-list(en:true),font:latin-serif,pos:center)}
    }
    if filled(section("abstract-en")){line([#strong[Abstract: ]#section("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if metadata.len()>0{context{if measure(first-note,width:146mm).height >= 47mm{first-note}}}
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{[（#n.last()）]}
    else{numbering("①",n.last())}
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(weight:"bold")
  show heading:set par(first-line-indent:2em,leading:12.9pt,spacing:12.9pt,justify:false)
  show heading:set align(left)
  show heading:set block(above:12.9pt,below:12.9pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:9pt)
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
  if filled(section("body")){section("body")}
  if filled(section("appendix")){{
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
  if not meta.is_blind and filled(section("acknowledgements")){heading(numbering:none)[致谢];section("acknowledgements")}
  if filled(section("bibliography")){
    line([参考文献：],sz:10.5pt,w:"bold",keep:true)
    {set par(justify:false);render-bib(section("bibliography"),size:9pt,leading:5pt,entry-spacing:5pt)}
  }
}
