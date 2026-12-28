#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let valid(x)=x not in (none,[],[ ],"")
  let phd=m("degree")=="doctoral"
  let en=m("language")=="english"
  let degree-cn=if phd{"博士論文"}else{"碩士論文"}
  let degree-en=if phd{"Doctoral Dissertation"}else{"Master Thesis"}
  let who=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let secure(k)=if meta.is_blind{""}else{m(k)}
  let cn-name=if en{secure("author_translation")}else{who}
  let en-name=if en{who}else{secure("author_translation")}
  let cn-title=if en{m("title_zh")}else{m("title")}
  let en-title=if en{m("title")}else{m("title_en")}
  let pg=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.7mm,right:31.7mm))
  let font-body=if en{latin-serif}else{zh-serif}
  set document(author:if who!=""{(who,)}else{()},title:m("title"))
  set text(font:font-body,size:12pt,top-edge:1em,bottom-edge:0pt,lang:if en{"en"}else{"zh"},region:if en{"US"}else{"TW"})
  set par(first-line-indent:(amount:2em,all:true),spacing:9pt,leading:6pt,justify:true)
  let row(x,font:zh-kai,size:16pt)=if valid(x){
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
      align(center,text(font:font,size:size,x))
    })
  }
  page(..pg,numbering:none,header:none,footer:none,{
    v(1fr)
    row([慈濟大學 #m("college") #m("department")])
    v(18pt)
    row(degree-cn)
    v(18pt)
    row(m("department_en"),font:latin-serif)
    row(m("college_en"),font:latin-serif)
    row("Tzu Chi University",font:latin-serif)
    row(degree-en,font:latin-serif)
    v(1.55fr)
    row(cn-title)
    if valid(en-title){v(22pt);row(en-title,font:latin-serif)}
    v(1.35fr)
    row(cn-name)
    row(en-name,font:latin-serif)
    v(1.2fr)
    if secure("supervisor")!="" {row([指 導 教 授：#secure("supervisor")])}
    if secure("supervisor_en")!="" {row(secure("supervisor_en"),font:latin-serif)}
    v(.7fr)
    row(m("roc_date"))
    if valid(m("date_en")){v(18pt);row(m("date_en"),font:latin-serif)}
    v(1fr)
  })
  if valid(slots.body) or valid(s("abstract")) or valid(s("abstract-en")) or valid(s("abstract-zh")){
    let page-num(style)=context{
      set par(first-line-indent:0pt)
      set text(font:latin-serif,size:11pt)
      align(center,counter(page).display(style))
    }
    set page(..pg,numbering:"I",footer:page-num("I"),header:none)
    counter(page).update(1)
    let title-page(t,x,listed:true,font:font-body)={
      show heading:h=>block(width:100%,sticky:true,below:18pt,{
        set text(font:font,size:18pt,weight:"bold")
        set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
        align(center,h.body)
      })
      heading(t,numbering:none,outlined:listed)
      set text(font:font)
      x
      pagebreak(weak:true)
    }
    if not meta.is_blind and valid(s("authorization")){
      title-page(if en{[Authorization]}else{[上網授權書]},s("authorization"),listed:false)
    }
    if not meta.is_blind and valid(s("approval")){
      title-page(if en{[Thesis Examination Committee Approval]}else{[論文口試委員會審定書]},s("approval"),listed:false)
    }
    if not meta.is_blind and valid(s("acknowledgements")){
      title-page(if en{[Acknowledgements]}else{[致謝辭]},s("acknowledgements"))
    }
    let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let zh-ab=if en{s("abstract-zh")}else{merge-primary("abstract-zh")}
    let en-ab=if en{merge-primary("abstract-en")}else{s("abstract-en")}
    if valid(zh-ab){
      title-page([論文提要],{
        zh-ab
        if not en and meta.keywords_list.len()>0{block(width:100%,{set par(first-line-indent:0pt);[*關鍵詞：*#meta.keywords_list.join("、")]})}
      },font:zh-serif)
    }
    if valid(en-ab){
      title-page([Abstract],{
        en-ab
        let kw=if en{meta.keywords_list}else{meta.keywords_en_list}
        if kw.len()>0{block(width:100%,{set par(first-line-indent:0pt);[*Keywords: *#kw.join(", ")]})}
      },font:latin-serif)
    }
    let ns(x)=if x.has("children"){x.children}else{(x,)}
    if ns(slots.body).any(x=>x.func()==heading){
      show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
        #it.body() #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context {
          let st=query(<tcu-main>).first(default:none)
          numbering(if st!=none and it.element.location().page()>=st.location().page(){"1"}else{"I"},..counter(page).at(it.element.location()))
        }
      ]))
      title-page(if en{[Table of Contents]}else{[目錄]},outline(title:none,depth:3,indent:1em),listed:false)
      context if query(figure.where(kind:table)).filter(f=>f.outlined).len()>0{
        title-page(if en{[List of Tables]}else{[表目錄]},outline(title:none,target:figure.where(kind:table)),listed:false)
      }
      context if query(figure.where(kind:image)).filter(f=>f.outlined).len()>0{
        title-page(if en{[List of Figures]}else{[圖目錄]},outline(title:none,target:figure.where(kind:image)),listed:false)
      }
    }
    set page(..pg,numbering:"1",footer:page-num("1"),header:none)
    counter(page).update(1)
    [#metadata(none)<tcu-main>]
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      if a.len()==1 and not en{[第#numbering("一",a.first())章]}else{numbering("1.1",..a)}
    })
    let reset()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    show heading:h=>{
      if h.level==1{pagebreak(weak:true);reset()}
      let fs=if h.level==1{18pt}else if h.level==2{14pt}else{12pt}
      block(width:100%,above:if h.level==1{0pt}else{15pt},below:8pt,sticky:true,{
        set text(font:font-body,size:fs,weight:"bold")
        set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
        if h.level==1{align(center,h)}else{align(left,h)}
      })
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:if en{[Equation]}else{[式]})
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    slots.body
    if valid(s("bibliography")) or valid(s("bib_manual")){
      heading(if en{[References]}else{[參考文獻]},numbering:none)
      if slots.bib_entries.len()>0{
        if valid(s("bib_manual")){s("bib_manual")}
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt,entry-spacing:6pt)
      }else if valid(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:6pt)}
      else{s("bib_manual")}
    }
    if valid(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let a=ns.pos()
        if a.len()==1{[#if en{[Appendix]}else{[附錄]} #numbering("A",a.first())]}else{numbering("A.1",..a)}
      })
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      if not ns(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
      s("appendix")
    }
  }
}
