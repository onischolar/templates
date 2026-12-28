#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let filled(v)=v!=none and v!=""
  let relations=authors.map(a=>a.affiliation_list).flatten()
  let units=relations.map(a=>a.name).filter(filled).dedup()
  let en-unit(u)={
    let hit=relations.find(x=>x.name==u and filled(x.at("name_en",default:none)))
    if hit!=none {hit.name_en}
  }
  let names(en:false)={
    let k=if en {"name_en"}else{"name"}
    let show-auth=authors.filter(a=>filled(a.at(k,default:none)))
    let show-units=units.filter(u=>not en or en-unit(u)!=none)
    if show-auth.len()>0 {
      align(center,block(sticky:true,above:5pt,below:5pt,show-auth.map(a=>{
        let n=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in show-units).map(u=>str(units.position(x=>x==u)+1))
        [#a.at(k)#if units.len()>1 and n.len()>0 {super(n.join(","))}]
      }).join(if en {", "}else{"，"})))
      if show-units.len()>0 {
        let line=show-units.map(u=>[#if units.len()>1 {[#(units.position(x=>x==u)+1). ]}#if en {en-unit(u)}else{u}]).join(if en {"; "}else{"；"})
        align(center,block(sticky:en,below:10pt,if en {[(#line)]}else{[（#line）]}))
      }
    }
  }
  let style(body,sz:10.5pt,pitch:22pt,indent:0pt,font:zh-serif,lang:"zh",just:false)={
    set text(font:font,size:sz,lang:lang,top-edge:sz,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),justify:just,leading:pitch - sz,spacing:pitch - sz)
    body
  }
  let fld(k,v)=if filled(v) {block(sticky:true,above:5pt,[#strong(k)#v])}
  let band=(("[收稿日期]","received_date"),("[基金项目]","funding"),("[作者简介]","author_biography"))
    .filter(((_,k))=>named and filled(value(k)))
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set footnote.entry(separator:line(length:75pt,stroke:.45pt))
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  context {
  let list=query(heading.where(level:1))
  let intro=list.len()>0 and list.first().body==[引言]
  set heading(numbering:(..n)=>{
    let ns=n.pos()
    if ns.len()==1 {
      let x=ns.first() - (if intro {1}else{0})
      if x>0 {numbering("一、",x)}else {""}
    } else {numbering(if ns.len()==2 {"（一）"}else if ns.len()==3 {"1."}else if ns.len()==4 {"（1）"}else{"1)"},ns.last())}
  })
  show heading:set block(sticky:true,above:9pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-kai,size:11pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:5):set text(font:zh-serif,size:10.5pt,weight:"regular")
  set table(stroke:(x,y)=>(left:if x>0 {.45pt}else{none},top:if y==0 {.8pt}else{.45pt}),inset:(x:4pt,y:3pt),align:center)
  show table:it=>block(stroke:(bottom:1pt),style(it,sz:9pt,pitch:13pt))
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  align(center,block(sticky:true,below:15pt,style([
    #meta.title#if band.len()>0 {footnote(style(band.map(((s,k))=>[#text(font:zh-sans,s)#value(k)]).join(linebreak()),sz:7.5pt,pitch:12pt),numbering:i=>"")}
  ],sz:22pt,pitch:29pt,font:zh-sans)))
  if filled(value("subtitle")) {
    align(center,block(sticky:true,below:14pt,style([——#value("subtitle")],sz:16pt,pitch:21pt,font:zh-sans)))
  }
  if named {style(names(),sz:12pt,pitch:20pt)}
  {
    show:style.with(font:zh-kai,pitch:17pt)
    fld("摘要：",slots.at("abstract",default:none))
    if meta.keywords_list.len()>0 {fld("关键词：",meta.keywords_list.join("；"))}
  }
  {
    let codes=(("[中图分类号]","clc"),("[文章编号]","article_number"))
      .filter(((_,k))=>filled(value(k))).map(((s,k))=>[#s #value(k)])
    let idx=if "abstract" in slots or codes.len()>0 {[#text(font:zh-sans,[\[文献标识码\]]) A]}else{none}
    if idx!=none {
      let cl=if filled(value("clc")) {codes.slice(0,1)}else{()}
      let article=if filled(value("article_number")) {codes.slice(if filled(value("clc")){1}else{0})}else{()}
      block(above:7pt,below:12pt,style((cl+(idx,)+article).join(h(1.5em)),sz:9pt,pitch:15pt))
    }
  }
  style(slots.body,indent:21pt,just:true)
  if slots.bibliography not in (none,[],[ ]) {
    align(center,block(sticky:true,above:11pt,below:6pt,text(font:zh-sans,size:10.5pt,[\[参考文献\]])))
    show:style.with(sz:7.5pt,pitch:12pt)
    let xs=slots.bib_entries.filter(e=>e.lang=="zh")+slots.bib_entries.filter(e=>e.lang!="zh")
    {slots.at("bib_manual", default: none)}
    for (i,e) in xs.enumerate() {
      block(width:100%,breakable:true,below:4.5pt,inset:(left:17pt),{
        set par(first-line-indent:(amount:-17pt,all:true))
        [#if e.target!=none {[#metadata(none)#label(e.target)]}\[#(i+1)\] #e.body]
      })
    }
  }
  if filled(value("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:style.with(font:latin-serif,lang:"en",pitch:16pt)
    if filled(value("title_en")) {align(center,block(sticky:true,above:10pt,below:6pt,text(size:14pt,value("title_en"))))}
    if named {names(en:true)}
    fld("Abstract: ",slots.at("abstract-en",default:none))
    if meta.keywords_en_list.len()>0 {fld("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  if "appendix" in slots {
    {
      let ap-content=slots.appendix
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
        style(run.join(),indent:21pt,just:true)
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
    }
  }
  }
}
