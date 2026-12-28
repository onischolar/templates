#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let ar=str(get("lang",d:"en-AE")).starts-with("ar")
  let lng=if ar{"ar"}else{"en"}
  let tr(en,ara)=if ar{ara}else{en}
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let title=meta.title
  let phd=get("degree",d:"masters")=="phd"
  let degree=if phd{tr([Doctor of Philosophy],[دكتوراه الفلسفة])}else{tr([Master],[الماجستير])}
  let dept=get("department")
  let program=get("program")
  let college=get("college")
  let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let has-body= (
    filled(s("body")) or filled(s("abstract")) or filled(s("abstract_en")) or filled(s("abstract_ar")) or filled(s("bibliography")) or filled(s("appendix"))
    or filled(s("abbreviations"))
    or filled(s("symbols"))
    or (not meta.is_blind and (filled(s("biography")) or filled(s("acknowledgements")) or filled(s("funding")) or filled(s("ethics_approval")) or filled(s("publications"))))
  )
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(end,tr([Continued],[تابع]));v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{tr([Graduate Thesis],[رسالة جامعية])},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:1in,numbering:"i",number-align:center+bottom,footer-descent:18pt,footer:context align(center,numbering("i",here().page())))
  set text(font:latin-serif,size:12pt,lang:lng,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  let centered(x,size:12pt,bold:false)=if filled(x){align(center,text(size:size,top-edge:size,weight:if bold{"bold"}else{"regular"},x))}
  if named and filled(s("emblem")){
    {
      show figure:it=>it.body
      align(center,block(width:110pt,s("emblem")))
    }
  }else{v(80pt)}
  v(12pt)
  centered(title,size:14pt,bold:true)
  v(12pt)
  centered(tr([by],[إعداد]))
  centered(candidate)
  centered(dept)
  centered(college)
  centered(tr([University of Sharjah],[جامعة الشارقة]),bold:true)
  centered(tr([Sharjah, UAE],[الشارقة، الإمارات العربية المتحدة]))
  v(1fr)
  if named and (filled(get("supervisor")) or filled(get("co_supervisor"))){
    centered(tr([Supervisor(s)],[إشراف]))
    if filled(get("supervisor")){centered([#tr([Main Supervisor:],[المشرف الرئيسي:]) #get("supervisor")])}
    if filled(get("co_supervisor")){centered([#tr([Co-Supervisor:],[المشرف المشارك:]) #get("co_supervisor")])}
  }
  v(1fr)
  centered(tr([A Dissertation Submitted in Partial Fulfilment of the Requirements for the Degree of],[قدمت هذه الرسالة استكمالاً لمتطلبات الحصول على درجة]),size:14pt)
  centered([#degree#if filled(program){[ #tr([in],[في]) #program]}],size:14pt)
  v(12pt)
  centered(tr([University of Sharjah],[جامعة الشارقة]),size:14pt)
  centered(tr([Sharjah, UAE],[الشارقة، الإمارات العربية المتحدة]),size:14pt)
  if filled(get("submitted")){centered([#tr([Date:],[التاريخ:]) #get("submitted")],size:14pt)}
  v(42pt)
  if has-body{
    set heading(numbering:none)
    show heading:set text(size:12pt,top-edge:12pt,weight:"regular")
    show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
    show heading:set par(first-line-indent:0pt,justify:false)
    let front(b,c,listed:true,bold:false)={
      pagebreak(weak:true)
      {
        show heading.where(level:1):set align(center)
        heading(numbering:none,outlined:listed,text(weight:if bold{"bold"}else{"regular"},b))
      }
      c
    }
    // Current long template requires separate examination, abstracts and declarations.
    front(tr([EXAMINATION COMMITTEE PAGE],[صفحة لجنة المناقشة]),{
      if filled(candidate){par(tr([The examination committee approves the dissertation/thesis of #candidate.],[توافق لجنة المناقشة على رسالة #candidate.]))}
      v(36pt)
      if named{
        set par(leading:3.6pt,spacing:3.6pt)
        for i in range(1,5){
          let n=get("examiner_"+str(i))
          let af=get("examiner_"+str(i)+"_affiliation")
          if filled(n) or filled(af){
            block(width:100%,breakable:false,{
              if filled(n){grid(columns:(1fr,auto),column-gutter:8pt,align:(start+top,end+top),text(weight:"bold",n),tr(if i==1{[Committee Chair]}else{[member]},if i==1{[رئيس اللجنة]}else{[عضو]}))}
              if filled(af){text(weight:"bold",af)}
            })
            v(12pt)
          }
        }
      }
      v(1fr)
      if filled(get("approved")){centered([© #get("approved")])}
      centered(candidate)
      centered(tr([All Rights Reserved],[جميع الحقوق محفوظة]))
      v(55pt)
    },bold:true)
    // Keep English then Arabic to match the current university long template.
    if filled(if ar{s("abstract_en")}else{merge-primary("abstract_en")}) {
      set text(lang:"en",dir:ltr)
      front([Abstract],{
        let e=if ar{get("title_en")}else{title}
        centered(e,size:14pt)
        centered(candidate,size:14pt)
        set par(first-line-indent:36pt,justify:true)
        let ab=if ar{s("abstract_en")}else{merge-primary("abstract_en")}
        if filled(ab){ab}
      })
    }
    if filled(if ar{merge-primary("abstract_ar")}else{s("abstract_ar")}) {
      set text(lang:"ar",dir:rtl)
      front([ملخص (باللغة العربية)],{
        if filled(get("title_ar")) and not ar{centered(get("title_ar"),size:14pt)}
        set par(first-line-indent:36pt,justify:true)
        let ab=if ar{merge-primary("abstract_ar")}else{s("abstract_ar")}
        if filled(ab){ab}
      },bold:true)
    }
    front(tr([Author’s Biographical Sketch],[السيرة الذاتية للباحث]),{
      set par(first-line-indent:36pt,justify:true)
      if named and filled(s("biography")){s("biography")}
    })
    front(tr([Declaration],[الإقرار]),{
      set par(first-line-indent:36pt,justify:true)
      if named and filled(s("declaration")){s("declaration")}
      v(32pt)
      if named and filled(s("signature")){
        show figure:it=>it.body
        block(width:48mm,s("signature"))
      }
      line(length:100%,stroke:.5pt)
      if filled(candidate){candidate}
      v(42pt)
      line(length:100%,stroke:.5pt)
      if named and filled(get("declaration_date")){get("declaration_date")}else{tr([Date],[التاريخ])}
    })
    front(tr([Acknowledgments],[الشكر والتقدير]),{
      set par(first-line-indent:36pt,justify:true)
      if named{
        if filled(s("acknowledgements")){s("acknowledgements");parbreak()}
        if filled(s("funding")){s("funding");parbreak()}
        if filled(s("ethics_approval")){s("ethics_approval");parbreak()}
      }
    })
    front(tr([Publications associated with this research],[المنشورات المرتبطة بهذا البحث]),{
      if named and filled(s("publications")){s("publications")}
    },bold:true)
    front(tr([Table of Contents],[فهرس المحتويات]),{
      set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:15.6pt)
      show outline.entry: set block(above:15.6pt,below:0pt)
      show outline.entry.where(level:1): e=>if e.element.func()==heading and e.element.supplement==tr([Appendix],[ملحق]){
        block(width:100%,link(e.element.location(),{
          tr([Appendix],[ملحق]);h(.3em);e.prefix();h(.4em);e.body();box(width:1fr,repeat[.]);e.page()
        }))
      }else{e}
      outline(title:none,depth:4,target:heading.where(outlined:true))
    },listed:false)
    if filled(s("abbreviations")){front(tr([LIST OF ABBREVIATIONS],[قائمة الاختصارات]),s("abbreviations"),bold:true)}
    if filled(s("symbols")){front(tr([LIST OF SYMBOLS],[قائمة الرموز]),s("symbols"),bold:true)}
    context{
      front(tr([List of Figures],[قائمة الأشكال]),{
        set par(first-line-indent:0pt,leading:0pt,spacing:15.6pt,justify:false)
        show outline.entry: set block(above:15.6pt,below:0pt)
        if query(figure.where(kind:image)).len()>0{outline(title:none,target:figure.where(kind:image))}
      })
      front(tr([List of Tables],[قائمة الجداول]),{
        set par(first-line-indent:0pt,leading:0pt,spacing:15.6pt,justify:false)
        show outline.entry: set block(above:15.6pt,below:0pt)
        if query(figure.where(kind:table)).len()>0{outline(title:none,target:figure.where(kind:table))}
      })
    }
    counter(page).update(0)
    pagebreak(weak:true)
  }
  set page(numbering:if has-body{"1"}else{none},number-align:center+bottom,footer-descent:18pt,footer:if has-body{context align(center,counter(page).display("1"))}else{none})
  set text(font:latin-serif,lang:lng,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:36pt,justify:true,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,top-edge:12pt,weight:"regular")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):it=>underline(it)
  set figure(numbering:"1",gap:7pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set table(align:start+top,inset:(x:4pt,top:3pt,bottom:7pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:3pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  let chapter-no(..ns)={
    let xs=ns.pos()
    if xs.len()==1{if ar{[الفصل #xs.first()]}else{[Chapter #numbering("I",xs.first()).]}}
    else{numbering("1.1",..xs)}
  }
  if filled(s("body")){
    counter(heading).update(0)
    set heading(numbering:chapter-no)
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      v(36pt)
      align(center,{
        set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
        counter(heading).display(it.numbering)
        linebreak()
        it.body
      })
      v(26pt)
    }
    s("body")
  }
  if filled(s("bibliography")){
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,tr([References],[المراجع]))
    }
    set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:15.6pt)
    render-bib(s("bibliography"),hanging-indent:36pt)
  }
  if filled(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[ملحق]))
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      align(start,text(size:14pt,weight:"bold",[#tr([Appendix],[ملحق]) #counter(heading).display("A") #it.body]))
    }
    s("appendix")
  }
}
