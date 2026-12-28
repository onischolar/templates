#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x!=none and x!="" and x!=[]
  let blind=m("is_blind",d:false)
  let authors=if blind {()} else {m("authors",d:())}
  let units(a)=a.at("affiliation_list",default:()).filter(x=>has(x.name))
  let all-units=authors.map(units).flatten()
  let unit-keys=all-units.map(u=>u.name).dedup()
  let unit-number(name)=str(unit-keys.position(k=>k==name)+1)
  let cn=zh-serif
  let en=latin-serif
  let hei=zh-sans
  let kai=zh-kai
  let size=10.5pt
  let step=33.05pt
  let gap=step - size
  let left-title=[铁 道 建 筑]
  let part(k,lead,tail)=if has(m(k)) {[#lead#m(k)#tail]} else {[]}
  let complete-issue=(part("issue_year",[],[年]),part("issue_volume",[第],[卷]),part("issue_number",[第],[期])).filter(has).join()
  let tag(k,v)=if has(v) {[#text(font:hei,k)#v]} else {[]}
  let author-line(english)={
    let key=if english {"name_en"} else {"name"}
    authors.filter(a=>has(a.at(key,default:""))).map(a=>{
      let marks=units(a).map(u=>unit-number(u.name)).dedup()
      [#a.at(key)#if marks.len()>0 {super(marks.join(","))}]
    }).join(if english {[, ]} else {[，]})
  }
  let unit-line(english)={
    let parts=unit-keys.map(k=>{
      let value=if english {all-units.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(has)} else {k}
      if has(value) {[#unit-number(k). #value]} else {[]}
    }).filter(has)
    if parts.len()>0 {[(#parts.join(if english {[; ]} else {[；]}))]} else {[]}
  }
  let dates=(tag([收稿日期: ],m("received")),tag([修回日期: ],m("revised"))).filter(has).join([；])
  let person=authors.first(default:none)
  let corr=authors.find(v=>has(m("corresponding")) and v.name==m("corresponding"))
  let biography(a,k,detail)=if a!=none and (has(detail) or has(a.at("email",default:""))) {
    [#tag(k,a.name)#detail#if has(a.at("email",default:"")) {[ #linebreak()E-mail：#a.email]}]
  } else {[]}
  let notes=(dates,tag([基金项目: ],m("funding")),biography(person,[第一作者: ],m("first_bio")),
    biography(corr,[通信作者: ],m("corresponding_bio"))).filter(has)
  set document(title:m("title"),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:16mm,top:31mm,bottom:21mm),columns:2,
    header-ascent:2%,footer-descent:16%,
    header:context {
      let n=counter(page).get().first()
      let odd=calc.rem(n,2)==1
      let run()={
        set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
        set text(font:cn,size:9pt,top-edge:9pt,bottom-edge:0pt)
        if odd {
          grid(columns:(1fr,1.15fr,1fr),align:(left,center,right),
            [],left-title,(if n==1 {move(dy:6.9pt,text(font:en,str(n)))} else {text(font:en,str(n))}))
          v(4.4pt)
          grid(columns:(1fr,1.15fr,1fr),align:(left,center,right),
            complete-issue,text(font:en,[Railway Engineering]),[])
          v(3.6pt)
          line(length:100%,stroke:.5pt)
          v(.9pt)
          line(length:100%,stroke:.35pt)
        } else {
          grid(columns:(.5fr,1.3fr,.45fr),align:(left,right,right),
            text(font:en,str(n)),left-title,part("issue_year",[],[年]))
          v(4.6pt)
          line(length:100%,stroke:.4pt)
        }
      }
      if odd {move(dy:0pt,run())} else {move(dy:-8.8pt,run())}
    },
    footer:context {
      let n=counter(page).get().first()
      if n>1 and calc.rem(n,2)==1 {align(center,text(font:en,size:9pt,str(n)))}
    })
  set columns(gutter:21.2pt)
  set text(font:cn,lang:"zh",size:size,top-edge:size,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(font:cn,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.25pt,spacing:6.25pt,justify:false)
  let line-center(content,font,size,above:0pt,below:0pt,weight:"regular")=if has(content) {
    block(width:100%,above:above,below:below,sticky:true,{
      set par(first-line-indent:0pt,leading:calc.max(3pt,19.3pt - size),spacing:0pt,justify:false)
      align(center,text(content,font:font,weight:weight,size:size,top-edge:size,bottom-edge:0pt))
    })
  }
  let field(label,content,font,size,step:19.3pt,above:0pt)=if has(content) {
    block(width:100%,above:above,below:0pt,{
      set text(font:font,size:size,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:true)
      if has(label) {strong(label)}
      content
    })
  }
  let keywords=m("keywords_list",d:())
  let keywords-en=m("keywords_en_list",d:())
  let front=block(width:100%,{
    if not blind {field([],tag([文章编号：],m("article_number")),cn,10.5pt)}
    line-center(m("title"),hei,22pt,above:25pt,below:15pt)
    if not blind {
      line-center(author-line(false),kai,14pt,above:8pt,below:8pt)
      line-center(unit-line(false),cn,9pt,above:2pt,below:12pt)
    }
    field([摘要　],s("abstract"),kai,size,step:31.2pt,above:8pt)
    if keywords.len()>0 {field([关键词　],keywords.join("；"),kai,size,step:31.2pt,above:9pt)}
    let editors=(tag([中图分类号　],m("clc")),tag([文献标识码：],m("document_code")),
      if not blind {tag([DOI：],m("doi"))} else {[]}).filter(has)
    if editors.len()>0 {field([],editors.join([　　　]),cn,size,above:11pt)}
  })
  let english-tail=block(width:100%,{
    let has-english=has(m("title_en")) or has(s("abstract-en")) or keywords-en.len()>0
    if has-english {
      line-center(m("title_en"),en,16pt,above:15pt,below:8pt)
      if not blind {
        line-center(author-line(true),en,12pt,above:4pt,below:5pt)
        line-center(unit-line(true),en,9pt,above:3pt,below:8pt)
      }
      field([Abstract　],s("abstract-en"),en,size,step:31.2pt,above:8pt)
      if keywords-en.len()>0 {field([Key words　],keywords-en.join("; "),en,size,above:9pt)}
    }
    if not blind and has(s("author-profiles")) {
      field([作者介绍　],s("author-profiles"),cn,size,above:12pt)
    }
  })
  set heading(numbering:"1.1")
  show heading:it=>context {
    let numbers=counter(heading).at(it.location())
    let intro=it.level==1 and it.numbering!=none and numbers==(1,) and it.body.has("text") and it.body.text in ("引言","绪论")
    if intro {counter(heading).update(0)} else {
      let marker=if it.numbering==none {[]} else {numbering(it.numbering,..numbers)}
      let ts=if it.level==1 {12pt} else {10.5pt}
      block(width:100%,sticky:true,above:10pt,below:gap,{
        set par(first-line-indent:0pt,justify:false)
        text(font:if it.level<=2 {hei} else {kai},size:ts,top-edge:ts,bottom-edge:0pt,
          [#marker#if has(marker) {h(.7em)}#it.body])
      })
    }
  }
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:it=>context {
    let n=if it.numbering==none {""} else {str(it.counter.get().first())}
    block(width:100%,sticky:it.kind==table,align(center,{
      set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
      text(font:cn,size:9pt,[#it.supplement#if has(n) {h(.25em);n}#h(.55em)#it.body])
    }))
  }
  set figure(gap:5pt)
  show figure.where(kind:image,placement:none):set block(above:size + gap,below:size + gap)
  show figure.where(kind:image):it=>context{
    if it.placement!=none{set place(clearance:calc.max((size + gap).to-absolute(),place.clearance.to-absolute()));it}else{it}
  }
  set table(stroke:none,inset:(x:3.4pt,y:2.8pt),align:center+horizon)
  show table:it=>{
    let head=it.children.first(default:none)
    if head!=none and head.func()==table.header and not it.children.any(c=>c.func() in (table.hline,table.vline)) {
      let args=it.fields()
      let body=args.remove("children")
      table(..args,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt),
        repeat:head.at("repeat",default:true)),..body.slice(1),table.hline(stroke:.75pt))
    } else {it}
  }
  show table:set text(font:cn,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let article(attach-note:true)={
    if attach-note and not blind and notes.len()>0 {
      block(above:0pt,below:0pt,footnote(numbering:(_)=>[],notes.join(linebreak())))
      counter(footnote).update(0)
    }
    s("body")
    if has(s("appendix")){
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children", default:(ap-content,))
      let starts=ap-items.enumerate().filter(pair=>pair.last().func()==heading and pair.last().depth==1).map(pair=>pair.first())
      let bounds=(0,)+starts.slice(calc.min(1,starts.len()))+(ap-items.len(),)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      },supplement:[附录])
      if starts.len()==0 {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
      }
      for index in range(bounds.len()-1) {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index+1,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        ap-items.slice(bounds.at(index),bounds.at(index+1)).join()
      }
    }
    if not blind and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
    let refs=slots.at("bib_entries",default:())
    if refs.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:10pt,below:6pt,align(center,text(font:cn,size:9pt,weight:"bold",[参考文献])))
      set text(font:cn,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:21pt,leading:5.3pt,spacing:5.3pt,justify:true)
      let translations=m("references_en").split("\n").map(l=>l.split("|")).filter(r=>r.len()==2 and has(r.last()))
      {slots.at("bib_manual", default: none)}
      for (i,e) in refs.enumerate() {
        [#e.label#h(.55em)#e.body#if e.target!=none {label(e.target)}]
        let counterpart=if e.lang=="zh" {translations.find(r=>r.first()==str(i+1))} else {none}
        if counterpart!=none {linebreak();text(font:en,counterpart.last())}
        parbreak()
      }
    }
  }
  context {
    if measure(front,width:178mm).height < 20cm {
      place(top,scope:"parent",float:true,clearance:17pt,front)
      article()
    } else {
      set page(columns:1)
      front
      set page(columns:2)
      article()
    }
    if has(m("title_en")) or has(s("abstract-en")) or keywords-en.len()>0 or (not blind and has(s("author-profiles"))) {
      if measure(english-tail,width:178mm).height < 19cm {
        place(bottom,scope:"parent",float:true,clearance:15.6pt,english-tail)
      } else {
        set page(columns:1)
        english-tail
      }
    }
  }
}
