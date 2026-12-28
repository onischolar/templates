#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x!=none and x!="" and x!=[]
  let blind=m("is_blind",d:false)
  let authors=if blind {()} else {m("authors",d:())}
  let units(author)=author.at("affiliation_list",default:()).filter(u=>has(u.name))
  let all=authors.map(units).flatten()
  let names=all.map(u=>u.name).dedup()
  let num(name)=str(names.position(k=>k==name)+1)
  let cn=zh-serif
  let en=latin-serif
  let hei=zh-sans
  let body-size=12pt
  let pitch=23.4pt
  let gap=pitch - body-size
  let small=10.5pt
  let rows(k)=m(k).split("\n").map(l=>l.split("|")).filter(r=>r.len()==2 and has(r.last()))
  let value(r,k)={ let match=r.find(x=>x.first()==k); if match==none {""} else {match.last()} }
  let author-line(english)={
    let key=if english {"name_en"} else {"name"}
    authors.filter(a=>has(a.at(key,default:""))).map(a=>{
      let mark=if names.len()>1 {units(a).map(u=>num(u.name)).dedup()} else {()}
      [#a.at(key)#if mark.len()>0 {super(mark.join(","))}]
    }).join(if english {[, ]} else {[，]})
  }
  let unit-line(english)={
    let ls=names.map(k=>{
      let name=if english {all.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(has)} else {k}
      if has(name) {
        if names.len()>1 {[#num(k). #name]} else {[#name]}
      } else {[]}
    }).filter(has)
    if ls.len()>0 {[（#ls.join(if english {[; ]} else {[；]})）]} else {[]}
  }
  let field(k,v)=if has(v) {[#text(font:hei,k)#v]} else {[]}
  let biographies=if authors.len()>0 {
    let first=authors.first()
    let bio=m("first_bio")
    let list=rows("senior_bios")
    let senior=authors.slice(1).map(a=>{
      let detail=value(list,a.name)
      if has(detail) {[#a.name#detail]} else {[]}
    }).filter(has)
    let lead=if has(bio) {([#first.name#bio#if has(first.at("email",default:"")) {[，#first.email]}],)} else {()}
    if lead.len()+senior.len()>0 {field([作者简介：],(lead+senior).join(linebreak()))} else {[]}
  } else {[]}
  let note=(field([收稿日期：],m("received")),field([基金项目：],m("funding")),biographies).filter(has)
  set document(title:m("title"),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:27.3mm,bottom:30mm))
  set text(font:cn,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:24pt,all:true),leading:gap,spacing:gap,justify:true)
  show raw.where(block:true):oni-raw-block
  set footnote.entry(separator:line(length:144pt,stroke:.7pt),clearance:10pt,gap:6pt)
  show footnote.entry:set text(font:cn,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.7pt,spacing:2.7pt,justify:false)
  let center-line(content,font,size,above:0pt,below:0pt,weight:"regular",line-step:pitch)=if has(content) {
    block(width:100%,sticky:true,above:above,below:below,{
      set par(first-line-indent:0pt,leading:calc.max(3pt,line-step - size),spacing:0pt,justify:false)
      align(center,text(content,font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight))
    })
  }
  let paragraph(label,content,english:false,size:body-size,above:0pt,after:0pt)=if has(content) {
    block(width:100%,above:above,below:after,{
      set text(font:if english {en} else {cn},size:size,top-edge:size,bottom-edge:0pt,lang:if english {"en"} else {"zh"})
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:true)
      if has(label) {
        if english {strong(label)} else {text(font:hei,label)}
      }
      content
    })
  }
  v(27pt)
  center-line(m("title"),hei,22pt,below:8pt,line-step:29pt)
  if not blind {
    center-line(author-line(false),cn,14pt,above:10pt,below:9pt)
    center-line(unit-line(false),cn,9pt,above:4pt,below:17pt)
  }
  if not blind and note.len()>0 {
    block(above:0pt,below:0pt,footnote(numbering:(_)=>[],note.join(linebreak())))
    counter(footnote).update(0)
  }
  paragraph([摘　要：],s("abstract"),above:17pt,after:4pt)
  let keywords=m("keywords_list",d:())
  if keywords.len()>0 {paragraph([关键词：],keywords.join("；"),above:gap,after:4pt)}
  let codes=(field([中图分类号：],m("clc")),field([文献标识码：],m("document_code")),
    if not blind {field([文章编号：],m("article_number"))} else {[]}).filter(has)
  if codes.len()>0 {paragraph([],codes.join([　　]),size:small,above:11pt,after:11pt)}
  center-line(m("title_en"),en,15pt,above:18pt,below:8pt,weight:"bold",line-step:22pt)
  if not blind {
    center-line(author-line(true),en,small,above:4pt,below:4pt)
    center-line(unit-line(true),en,small,above:2pt,below:8pt)
  }
  paragraph([Abstract: ],s("abstract-en"),english:true,above:16pt,after:4pt)
  let enkeys=m("keywords_en_list",d:())
  if enkeys.len()>0 {paragraph([Key words: ],enkeys.join("; "),english:true,above:gap,after:17pt)}
  set heading(numbering:"1.1")
  show heading:it=>context {
    let current=counter(heading).at(it.location())
    let introductory=it.level==1 and it.numbering!=none and current==(1,) and it.body.has("text") and it.body.text in ("引言","绪论")
    if introductory {counter(heading).update(0)} else {
      let number=if it.numbering==none {[]} else {numbering(it.numbering,..current)}
      let size=if it.level==1 {16pt} else if it.level==2 {14pt} else {12pt}
      block(width:100%,sticky:true,above:13pt,below:gap,{
        set par(first-line-indent:0pt,justify:false)
        text(font:hei,size:size,weight:"bold",top-edge:size,bottom-edge:0pt,[#number#if has(number) {h(.35em)}#it.body])
      })
    }
  }
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let figs=rows("figure_titles_en")
  let tables=rows("table_titles_en")
  show figure.caption:it=>context {
    let tab=it.kind==table
    let size=if tab {10.5pt} else {9pt}
    let n=if it.numbering==none {""} else {str(numbering(it.numbering,..it.counter.get()))}
    let twin=value(if tab {tables} else {figs},n)
    block(width:100%,sticky:tab,align(center,{
      set par(first-line-indent:0pt,leading:15.7pt - size,spacing:0pt,justify:false)
      text(font:hei,size:size,weight:"bold",top-edge:size,bottom-edge:0pt,[#it.supplement#if has(n) {h(.28em);n}#h(.48em)#it.body])
      if has(twin) {linebreak();text(font:en,size:size,weight:"bold",top-edge:size,bottom-edge:0pt,[#(if tab {"Table "} else {"Fig. "})#n #twin])}
    }))
  }
  set figure(gap:6pt)
  show figure.where(kind:image):it=>context {
    let separation=text.size+par.leading
    if it.placement==none {block(above:separation,below:separation,it)}
    else {set place(clearance:calc.max(separation.to-absolute(),place.clearance.to-absolute()));it}
  }
  set table(stroke:none,inset:(x:4pt,y:2.6pt),align:center+horizon)
  show table:it=>{
    let head=it.children.first(default:none)
    if head!=none and head.func()==table.header and not it.children.any(c=>c.func() in (table.hline,table.vline)) {
      let args=it.fields()
      let others=args.remove("children")
      table(..args,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.4pt),
        repeat:head.at("repeat",default:true)),..others.slice(1),table.hline(stroke:.8pt))
    } else {it}
  }
  show table:set text(font:cn,size:small,top-edge:small,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  s("body")
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    block(sticky:true,above:15pt,below:14pt,text(font:hei,size:14pt,top-edge:14pt,bottom-edge:0pt,[参考文献：]))
    let translations=rows("references_en")
    set text(font:cn,size:12pt,top-edge:12pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,hanging-indent:16pt,leading:3.6pt,spacing:3.6pt,justify:true)
    {slots.at("bib_manual",default:none)}
    for (i,e) in bib.enumerate() {
      [#e.label#h(.32em)#e.body#if e.target!=none {label(e.target)}]
      let english=if e.lang=="zh" {value(translations,str(i+1))} else {""}
      if has(english) {linebreak();[（#text(font:en,english)）]}
      parbreak()
    }
  }
  if has(s("appendix")) {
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
  if not blind {
    let contact=(field([联系人：],m("contact_name")),field([通信地址：],m("contact_address")),
      field([联系电话：],m("contact_phone")),field([E-mail：],m("contact_email"))).filter(has)
    if contact.len()>0 {paragraph([],contact.join(linebreak()),size:small,above:14pt)}
  }
}
