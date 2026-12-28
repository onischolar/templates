#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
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

  let m(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:[])
  let have(x) = x != none and x != "" and x != []
  let blind = meta.at("is_blind",default:false)
  let names = if blind {()} else {meta.at("authors",default:())}
  let cn = zh-serif
  let en = latin-serif
  let black = zh-sans
  let kai = zh-kai
  let pitch = 14.35pt
  let body-size = 10.5pt
  let note = 9pt
  let gap = pitch - body-size
  let rows(k) = m(k).split("\n").map(r=>r.split("|")).filter(r=>r.len()==2 and have(r.last()))
  let value(data,k) = {let found=data.find(r=>r.first()==k);if found==none {""}else{found.last()}}
  let units(a) = a.at("affiliation_list",default:()).filter(u=>have(u.name))
  let pool = names.map(units).flatten()
  let keys = pool.map(u=>u.name).dedup()
  let idx(n) = str(keys.position(k=>k==n)+1)
  let field(label,v) = if have(v) {[#label#v]} else {[]}
  let author-line(english) = names.filter(a=>have(a.at(if english {"name_en"}else{"name"},default:""))).map(a=>{
    let display = a.at(if english {"name_en"}else{"name"})
    let nums = units(a).map(u=>idx(u.name)).dedup()
    let star = have(m("corresponding")) and a.name==m("corresponding")
    [#display#if nums.len()>0 or star {super(nums.join(",") + if star {"*"}else{""})}]
  }).join(if english {[, ]}else{[，]})
  let unit-line(english) = {
    let values = keys.map(k=>{
      let v = if english {pool.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(have)} else {k}
      if have(v) {[#idx(k). #v]}else{[]}
    }).filter(have)
    if values.len()>0 {[(#values.join(if english {[; ]}else{[；]}))]}else{[]}
  }
  set document(title:m("title"),author:names.map(a=>a.name))
  set page(width:21cm,height:28.5cm,margin:(x:2cm,top:3.15cm,bottom:2cm),columns:2,
    header-ascent:6.75pt,header:line(length:100%,stroke:.75pt))
  set columns(gutter:21.25pt)
  set text(font:cn,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,
    overhang:false,cjk-latin-spacing:auto)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  show raw.where(block:true):oni-raw-block
  let center-row(content,size,font,above:0pt,below:gap,weight:"regular",style:"normal") = if have(content) {
    block(width:100%,above:above,below:below,sticky:true,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      align(center,text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,style:style,content))
    })
  }
  let opening(tag,body,font:cn,language:"zh",after:0pt) = if have(body) {
    block(width:100%,inset:(x:21pt),above:pitch - note,below:after,{
      set text(font:font,lang:language,size:note,top-edge:note,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - note,spacing:pitch - note,justify:true)
      strong(tag)
      body
    })
  }
  let zh-key=meta.at("keywords_list",default:())
  let en-key=meta.at("keywords_en_list",default:())
  let front = block(width:100%,{
    v(pitch,weak:false)
    center-row(m("title"),18pt,black,below:pitch,weight:"bold")
    center-row(author-line(false),12pt,cn,below:pitch/2)
    center-row(unit-line(false),body-size,cn,below:pitch)
    opening([摘要：],s("abstract"))
    if zh-key.len()>0 {opening([关键词：],zh-key.join("；"))}
    opening([中图分类号：],m("clc"))
    center-row(m("title_en"),12pt,en,above:pitch,below:pitch/2,weight:"bold")
    center-row(author-line(true),12pt,en)
    center-row(unit-line(true),body-size,en,style:"italic")
    opening([Abstract: ],s("abstract-en"),font:en,language:"en")
    if en-key.len()>0 {opening([Keywords: ],en-key.join("; "),font:en,language:"en",after:pitch)}
  })
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:gap,below:gap)
  show heading.where(level:1):set text(font:black,size:12pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)
  show heading.where(level:1):set block(above:12pt,below:6pt)
  show heading.where(level:2):set text(font:black,weight:"bold")
  show heading.where(level:3):set text(font:kai,weight:"regular")
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let en-figures=rows("figure_titles_en")
  let en-tables=rows("table_titles_en")
  show figure.caption:it=>context {
    let tbl=it.kind==table
    let n=it.counter.get().first()
    let translated=value(if tbl {en-tables}else{en-figures},str(n))
    block(width:100%,sticky:tbl,align(center,{
      set par(first-line-indent:0pt,leading:pitch - note,spacing:pitch - note,justify:false)
      set text(font:cn,size:note,weight:"bold",top-edge:note,bottom-edge:0pt)
      [#it.supplement#if it.numbering!=none {h(.25em); str(n)}#h(.6em)#it.body]
      if have(translated) {
        linebreak()
        text(font:en,[#(if tbl {[Table ]}else{[Fig. ]})#n #translated])
      }
    }))
  }
  set figure(gap:6pt)
  show figure.where(kind:image): set block(above:14.35pt,below:14.35pt)
  show figure.where(kind:image): set place(clearance:14.35pt)
  set table(stroke:none,inset:(x:3.5pt,y:3pt),align:center+horizon)
  show table:t=>{
    let head=t.children.first(default:none)
    if head!=none and head.func()==table.header and not t.children.any(c=>c.func() in (table.hline,table.vline)) {
      let args=t.fields()
      let rest=args.remove("children")
      table(..args,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt),
        repeat:head.at("repeat",default:true)),..rest.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show table:set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:pitch - note,spacing:pitch - note,justify:false)
  show footnote.entry:set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:pitch - note,spacing:pitch - note,justify:false)
  let endnotes = {
    let refs=slots.at("bib_entries",default:())
    if refs.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      block(sticky:true,above:9pt,below:6pt,text(font:black,size:12pt,weight:"bold",[参考文献]))
      set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:4.7pt,spacing:4.7pt,justify:false)
      let translations=rows("reference_titles_en")
      {slots.at("bib_manual",default:none)}
      for (i,e) in refs.enumerate() {
        let t=if e.lang=="zh" {value(translations,str(i+1))}else{""}
        [#e.label#h(.75em)#e.body#if have(t) {linebreak();text(font:en,t)}#if e.target!=none {label(e.target)}]
        parbreak()
      }
    }
    if not blind {
      set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - note,spacing:pitch - note,justify:false)
      let grants=(m("funding"),m("funding_en")).filter(have)
      if grants.len()>0 {block(above:pitch,text(font:kai,grants.join(linebreak())))}
      let dates=(field([收稿日期：],m("received")),field([定稿日期：],m("finalized"))).filter(have)
      if dates.len()>0 {block(above:gap,dates.join([；　]))}
      let contacts=(field([投稿联系人：],m("submission_contact")),field([电话：],m("phone")),field([E-mail: ],m("email"))).filter(have)
      if contacts.len()>0 {block(above:gap,contacts.join([；　]))}
      let profiles=rows("author_bios")
      let bios=names.map(a=>{
        let b=value(profiles,a.name)
        if have(b) {
          [#strong(a.name) #b#if a.name==m("corresponding") {[（通信作者）]}]
        }else{[]}
      }).filter(have)
      let portrait=s("author-photo")
      if bios.len()>0 or have(portrait) {
        block(above:pitch,below:gap,sticky:true,strong([作者简介：]))
        if have(portrait) {
          show figure.where(kind:image):set figure(numbering:none,supplement:none)
          show figure.caption:_=>none
          portrait
        }
        bios.join(parbreak())
      }
    }
  }
  let story = {
    s("body")
    if have(s("appendix")){{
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
    if not blind and have(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
    endnotes
  }
  context {
    let width = 17cm
    if measure(front,width:width).height + 43pt < 23.35cm {
      place(top,scope:"parent",float:true,clearance:gap,front)
      story
    }else{
      set page(columns:1)
      front
      set page(columns:2)
      story
    }
  }
}
