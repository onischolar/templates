#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let p(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let ar=str(p("lang",d:"ar-SA")).starts-with("ar")
  let lng=if ar{"ar"}else{"en"}
  let tr(en,ara)=if ar{ara}else{en}
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=p("degree",d:"masters")=="phd"
  let ar-font=("Simplified Arabic",)+latin-serif
  let face=if ar{ar-font}else{latin-serif}
  let body-size=if ar{14pt}else{12pt}
  let heading-size=if ar{18pt}else{16pt}
  let leading=body-size*.5
  let full= (
    has(slot("body")) or has(slot("abstract")) or has(slot("abstract_ar")) or has(slot("abstract_en")) or has(slot("bibliography")) or has(slot("appendix"))
    or (not meta.is_blind and (has(slot("acknowledgements")) or has(slot("dedication"))))
  )
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(center,tr([Continued],[تابع]));v(4pt)})},repeat-caption:true)
  set document(title:if has(meta.title){meta.title}else{tr([Graduate thesis],[الرسالة العلمية])},author:if has(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:25.4mm,right:25.4mm,top:31.8mm,bottom:31.8mm),header:none,footer:none)
  set text(font:face,lang:lng,size:body-size,top-edge:body-size,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading)
  let middle(v,n:16pt,bold:true)=if has(v){align(center,text(size:n,top-edge:n,weight:if bold{"bold"}else{"regular"},v))}
  let degree(a)=if a{if phd{[الدكتوراه]}else{[الماجستير]}}else{if phd{[Doctoral Degree]}else{[Master Degree]}}
  let local(k,a)=if a and not ar{p(k+"_ar")}else{p(k)}
  let title(a)=if a==ar{meta.title}else if a{p("title_ar")}else{p("title_en")}
  let author(a)=if a==ar{candidate}else if a and named{p("author_ar")}else{""}
  let institutional(a)={
    set text(size:14pt,top-edge:14pt,weight:"bold")
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if a{
      [المملكة العربية السعودية]
      linebreak()
      [وزارة التعليم]
      linebreak()
      [جامعة الطائف]
    }else{
      [Kingdom of Saudi Arabia]
      linebreak()
      [Ministry of Education]
      linebreak()
      [Taif University]
    }
    if has(local("college",a)){linebreak();local("college",a)}
    if has(local("department",a)){linebreak();local("department",a)}
  }
  let cover-head(a)=grid(columns:(1fr,35mm),column-gutter:8pt,align:(start+top,end+top),institutional(a),if named and has(slot("emblem")){{show figure:it=>it.body;block(width:35mm,slot("emblem"))}}else{box(width:35mm,height:25mm)})
  let cover(a)={
    set text(lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},font:if a{ar-font}else{latin-serif},size:if a{14pt}else{12pt})
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    cover-head(a)
    v(1fr)
    middle(title(a),n:20pt)
    v(1fr)
    if has(author(a)){
      middle(if a{[رسالة مقدمة من]}else{[By]},n:16pt)
      middle(author(a),n:18pt)
    }
    v(1fr)
    middle(if a{[رسالة مقدمة لاستكمال متطلبات درجة #degree(a) #if has(local("program",a)){[ في #local("program",a)]}]}else{[A thesis submitted in partial fulfillment of the requirements for the #degree(a)]},n:16pt)
    if not a and has(local("program",a)){middle(local("program",a),n:16pt)}
    if has(local("minor",a)){middle(local("minor",a),n:16pt)}
    v(1fr)
    if named and (has(local("supervisor",a)) or has(local("co_supervisor",a))){
      middle(if a{[إشراف]}else{[Supervised By]},n:16pt)
      grid(columns:(1fr,1fr),column-gutter:8pt,align:center+top,
        {middle(local("supervisor",a),n:14pt);if not a or ar{middle(p("supervisor_affiliation"),n:12pt,bold:false)}},
        {middle(local("co_supervisor",a),n:14pt);if not a or ar{middle(p("co_supervisor_affiliation"),n:12pt,bold:false)}})
    }
    v(1fr)
    middle([#p("hijri_year") #p("submitted")],n:16pt)
  }
  cover(ar)
  if not ar and full{pagebreak();cover(true)}
  if full{
    pagebreak()
    cover-head(ar)
    v(1fr)
    middle(tr([Approval Sheet],[صفحة الموافقة]),n:16pt)
    v(10pt)
    middle(meta.title,n:20pt)
    v(1fr)
    if has(candidate){middle(tr([By],[رسالة مقدمة من]),n:16pt);middle(candidate,n:16pt)}
    v(12pt)
    middle(tr([COMMITTEE],[لجنة الحكم على الرسالة]),n:16pt)
    if named{
      for i in range(1,5){
        let name=p("examiner_"+str(i))
        if has(name){
          grid(columns:(2fr,1fr,40pt),column-gutter:8pt,align:start+top,
            {text(weight:"bold",name);if has(p("examiner_"+str(i)+"_affiliation")){linebreak();p("examiner_"+str(i)+"_affiliation")}},
            if i==1{tr([External Member],[عضواً خارجياً])}else if i==2{tr([Internal Member],[عضواً داخلياً])}else if i==3{tr([Member and Supervisor],[مشرفاً ومقرراً])}else{tr([Associate Member],[مشرفاً مشاركاً])},
            line(length:100%,stroke:.5pt))
          v(10pt)
        }
      }
      if has(p("approved")){v(12pt);[ #tr([Date of Discussion:],[تاريخ المناقشة:]) #p("approved") ]}
    }
    v(1fr)
    pagebreak()
    counter(page).update(2)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:14mm)
    set heading(numbering:none)
    show heading:set text(size:heading-size,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:leading+body-size*.5,below:leading,sticky:true)
    let front(h,c,listed:true)={
      pagebreak(weak:true)
      {show heading.where(level:1):set align(center);heading(numbering:none,outlined:listed,h)}
      v(10pt)
      c
    }
    let arabic-abstract=(if ar{slot("abstract")}else{none},slot("abstract_ar")).filter(has).join(parbreak())
    let english-abstract=(if not ar{slot("abstract")}else{none},slot("abstract_en")).filter(has).join(parbreak())
    if has(arabic-abstract) {
      set text(font:ar-font,lang:"ar",dir:rtl,size:14pt,top-edge:14pt)
      front([الخلاصة],{set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:7pt,spacing:7pt);arabic-abstract})
    }
    if has(english-abstract) {
      set text(font:latin-serif,lang:"en",dir:ltr,size:12pt,top-edge:12pt)
      front([Abstract],{set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:6pt,spacing:6pt);english-abstract})
    }
    if named and has(slot("acknowledgements")){front(tr([Acknowledgement],[الشكر]),slot("acknowledgements"))}
    if named and has(slot("dedication")){front(tr([Dedication],[الإهداء]),slot("dedication"))}
    front(tr([Table of Contents],[جدول المحتويات]),{
      set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:6pt)
      outline(title:none,depth:4,target:heading.where(outlined:true))
    },listed:false)
    context{
      if query(figure.where(kind:table)).len()>0{front(tr([List of Tables],[قائمة الجداول]),outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{front(tr([List of Figures],[قائمة الأشكال التوضيحية]),outline(title:none,target:figure.where(kind:image)))}
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if full{"1"}else{none},footer:if full{context align(center,counter(page).display("1"))}else{none},footer-descent:14mm)
  set text(font:face,lang:lng,size:body-size,top-edge:body-size,bottom-edge:0pt)
  set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:leading,spacing:leading)
  let ordinal=("الأول","الثاني","الثالث","الرابع","الخامس","السادس","السابع","الثامن","التاسع","العاشر")
  let chap(..nums)={
    let x=nums.pos()
    if x.len()==1{if ar and x.first()<=ordinal.len(){[الفصل #ordinal.at(x.first() - 1):]}else{[#tr([Chapter],[الفصل]) #x.first():]}}
    else{numbering("1.1",..x)}
  }
  set heading(numbering:chap)
  show heading:set text(size:heading-size,top-edge:heading-size,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:leading+body-size*.5,below:leading,sticky:true)
  show heading.where(level:1):it=>{
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    align(center,it)
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:8pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  show figure.caption:set text(size:body-size)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(inset:(x:4pt,top:4pt,bottom:7pt),align:start+top)
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  counter(heading).update(0)
  if has(slot("body")){slot("body")}
  if has(slot("bibliography")){
    pagebreak(weak:true)
    {show heading.where(level:1):set align(center);heading(numbering:none,tr([Bibliography],[المراجع]))}
    set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading)
    render-bib(slot("bibliography"),hanging-indent:1cm)
  }
  if has(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[ملحق]))
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    slot("appendix")
  }
}
