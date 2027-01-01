#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
      ("conflict","anonymous_conflict"),
      ("contributions","anonymous_contributions"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let records=people.map(a=>a.affiliation_list).flatten()
  let orgs=records.map(u=>u.name).filter(has).dedup()
  let enunit(n)=records.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let byline(en:false)=people.map(a=>{
    let n=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$"))!=none{n=a.name}
    let ns=a.affiliation_list.map(u=>orgs.position(x=>x==u.name)).filter(x=>x!=none).map(i=>str(i+1)).dedup()
    if has(n){[#n#if a.at("corresponding",default:false) or (orgs.len()>1 and ns.len()>0){super([#if orgs.len()>1{ns.join(",")}#if a.at("corresponding",default:false){text("*")}])}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let addresses(en:false)=orgs.enumerate().filter(((i,n))=>not en or enunit(n)!=none).map(((i,n))=>[
    #if orgs.len()>1{[#(i+1) ]}
    #if en{enunit(n).name_en}else{n}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let front(c,size:10.5pt,font:zh-serif,weight:"regular",style:"normal",where:left,sticky:false,above:5.25pt,below:5.25pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:size*.725,spacing:size*.725,justify:where==left)
      align(where,c)
    })
  }
  let labelled(k,c,en:false)=if has(c){front([#text(font:if en{latin-serif}else{zh-serif},weight:"bold",k) #c],font:if en{latin-serif}else{zh-serif})}
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.4pt),indent:0pt,gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.6pt,spacing:7.6pt,justify:false)
  let notices=if named{(
    if has(m("funding")){[［基金项目］#m("funding")]},
    if orgs.len()>0{[［作者单位］#addresses()]},
    if has(m("first_author_bio")){[［作者简介］#m("first_author_bio")]},
    if has(m("corresponding_bio")){[［通信作者］#m("corresponding_bio")]},
    if has(m("received_date")){[［收稿日期］#m("received_date")]},
  ).filter(has)}else{()}
  if has(m("article_type")){front([·#m("article_type")·],where:right,sticky:true)}
  front(meta.title,size:22pt,font:zh-serif,weight:"bold",where:center,sticky:true,above:10pt,below:10pt)
  if people.len()>0{front([#byline()#if notices.len()>0{footnote(numbering:_=>[],notices.join(linebreak()))}],where:center,sticky:true)}
  else if notices.len()>0{footnote(numbering:_=>[],notices.join(linebreak()))}
  if notices.len()>0{counter(footnote).update(0)}
  let abs(en:false)={
    let labels=if en{("Objective","Methods","Results","Conclusion")}else{("目的","方法","结果","结论")}
    let parts=("objective","methods","results","conclusions").zip(labels).map(((k,l))=>{
      let c=s("abstract-"+if en{"en-"+k}else{k})
      if has(c){[#strong(l)#h(.75em)#c]}
    }).filter(has)
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw){raw}
    if parts.len()>0{if has(raw){parbreak()};parts.join(parbreak())}
  }
  if has(abs()){labelled([［摘要］],abs())}
  if meta.keywords_list.len()>0{labelled([［关键词］],meta.keywords_list.join("；"))}
  let codes=(
    if has(m("classification")){[［中图分类号］#m("classification")]},
    if has(m("document_code")){[［文献标志码］#m("document_code")]},
  ).filter(has)
  if codes.len()>0{front(codes.join(h(1.5em)))}
  let has-english-content = (has(m("title_en")) or has(abs(en:true)) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")){front(m("title_en"),size:10.5pt,font:latin-serif,weight:"bold",sticky:true,above:8pt)}
    if has(byline(en:true)){front(byline(en:true),font:latin-serif,style:"italic",sticky:true)}
    if orgs.any(n=>enunit(n)!=none){front(addresses(en:true),font:latin-serif,style:"italic")}
    if has(abs(en:true)){labelled([［Abstract］],abs(en:true),en:true)}
    if meta.keywords_en_list.len()>0{labelled([［Key words］],meta.keywords_en_list.join("; "),en:true)}
  }
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:8.7pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold",top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.6pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true,width:100%)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:7.6pt,spacing:7.6pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
  if has(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(s("acknowledgements")){labelled([致谢],s("acknowledgements"))}
  labelled([伦理学声明],m("ethics"))
  labelled([利益冲突声明],m("conflict"))
  labelled([作者贡献声明],m("contributions"))
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    front([［参考文献］],weight:"bold",where:center,sticky:true,above:8pt)
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:7.6pt,entry-spacing:7.6pt)
  }
}
