#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let get(k)=slots.at(k,default:none)
  let has(k)=get(k) not in (none,[],[ ])
  let val(k)={let a=meta.at(k,default:"");if a==none {""} else {a}}
  let ar=meta.at("lang_code",default:"ar")=="ar"
  let tr(a,b)=if ar {a} else {b}
  let doctor=val("degree")=="doctor"
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let author=if authors.len()>0 {authors.join(", ")} else {""}
  let titlear=if ar {meta.title} else {val("title_ar")}
  let titleen=if ar {upper(val("title_en"))} else {upper(meta.title)}
  let authorar=if not named {""} else if ar {author} else {val("author_ar")}
  let authoren=if not named {""} else if ar {upper(val("author_en"))} else {upper(author)}
  let work=("body","abstract","abstract-en","abstract-ar","bibliography","appendix","dedication","acknowledgements","abbreviations").any(has)
  let year()={
    set text(lang:"en",dir:ltr)
    if val("year_g")!="" {val("year_g");[ (G)]}
    if val("year_g")!="" and val("year_h")!="" {" / "}
    if val("year_h")!="" {val("year_h");[ (H)]}
  }
  let letters=("أ","ب","ج","د","ه","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
  let abjad(n)=if n<=letters.len() {letters.at(n - 1)} else {str(n)}
  let font=("Times New Roman",)+latin-serif
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,[], "") {[Thesis]} else {meta.title},author:authors)
  set text(font:font,size:12pt,lang:tr("ar","en"),dir:tr(rtl,ltr),top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
  set align(tr(right,left))
  set par(justify:false,leading:12pt,spacing:12pt,first-line-indent:0.5in)
  show link:set text(fill:black)
  let logo(now-ar)=if has("cover-logo") {
    {
      show figure:set figure(numbering:none,outlined:false)
      show figure:set block(above:0pt,below:0pt)
      show figure.caption:_=>none
      align(if now-ar {right} else {left},block(width:50mm,get("cover-logo")))
    }
  }
  let cover(now-ar,reverse:false)={
    set text(lang:if now-ar {"ar"} else {"en"},dir:if now-ar {rtl} else {ltr})
    set par(justify:false,leading:12pt,spacing:12pt,first-line-indent:0pt)
    if not reverse {
      logo(now-ar)
      if not has("cover-logo") {v(40pt)}
    }
    align(center,{
      v(if reverse {28pt} else {8pt})
      if now-ar {
        block(text(size:18pt,titlear))
        if titleen not in (none,[], "") {block(text(lang:"en",dir:ltr,titleen))}
      } else {
        block(titleen)
        if titlear not in (none,[], "") {block(text(lang:"ar",dir:rtl,titlear))}
      }
      v(24pt)
      let program=if now-ar and not ar {val("program_ar")} else {val("program")}
      let dept=if now-ar and not ar {val("department_ar")} else {val("department")}
      let faculty=if now-ar and not ar {val("faculty_ar")} else {val("faculty")}
      if now-ar {
        [قدمت هذه الرسالة استكمالاً لمتطلبات درجة #if doctor {[الدكتوراه]} else {[الماجستير]}]
        if program!="" {[ في #program]}
        if dept!="" {[، #dept]}
        if faculty!="" {[، #faculty]}
        [، جامعة الملك سعود]
      } else {
        align(left,[
          A #if doctor {[dissertation]} else {[thesis]} submitted in partial fulfillment of the requirements for the
          #if doctor {[Doctor of Philosophy]} else {[Master Degree]}
          #if program!="" {[ in #program]}
          #if dept!="" {[, #dept]}
          #if faculty!="" {[, #faculty]}
          , King Saud University
        ])
      }
      v(1fr)
      let who=if now-ar {authorar} else {authoren}
      if who!="" {
        block(if now-ar {[إعداد الطالب]} else {[BY]})
        block(who)
      }
      if named and val("student_id")!="" {block(val("student_id"))}
      v(24pt)
      let supervisor=if now-ar and not ar {val("advisor_ar")} else {val("advisor")}
      if named and supervisor!="" {
        block(if now-ar {[تحت إشراف]} else {[Supervised by]})
        block(supervisor)
      }
      v(1fr)
      if val("year_g")!="" or val("year_h")!="" {block(year())}
    })
  }
  cover(ar)
  if work {
    pagebreak(weak:true)
    set page(numbering:if ar {abjad} else {"i"},header:context align(right,counter(page).display()),footer:none)
    {
      set par(justify:false,first-line-indent:0pt,leading:12pt,spacing:12pt)
      align(center,{block(if ar {titlear} else {titleen});if author!="" {block(if ar {authorar} else {authoren})}})
      if ar {
        [تمت مناقشة وإجازة الرسالة للحصول على درجة #if doctor {[الدكتوراه]} else {[الماجستير]}]
        if val("program")!="" {[ في تخصص #val("program")]}
        if val("defense_date")!="" {[ بتاريخ #val("defense_date")]}
      } else {
        [This #if doctor {[dissertation]} else {[thesis]} is approved as a creditable and independent investigation by a candidate for the #if doctor {[Doctor of Philosophy]} else {[Master Degree]}]
        if val("program")!="" {[ in #val("program")]}
        [ and is acceptable for meeting the requirements for this degree.]
        if val("defense_date")!="" {block(val("defense_date"))}
      }
      v(1fr)
      let members=if named {val("committee").split("\n").filter(x=>x!="")} else {()}
      let signature(person,role)={
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        align(if ar {left} else {right},block(width:88mm,{
          line(length:100%,stroke:.45pt)
          if person!="" {block(person)}
          grid(columns:(1fr,auto),align:(if ar {right} else {left},if ar {left} else {right}),role,tr([التاريخ],[Date]))
        }))
        v(19pt)
      }
      signature(if named {val("advisor")} else {""},tr([المشرف الرئيسي],[Thesis Advisor]))
      for m in members {signature(m,tr([عضو اللجنة],[Committee Member]))}
    }
    pagebreak(weak:true)
    set heading(numbering:none)
    show heading:set text(size:if ar {14pt} else {12pt},weight:if ar {"bold"} else {"regular"})
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set align(center)
    show heading:set block(above:12pt,below:12pt)
    show heading:it=>if ar {it} else {upper(it)}
    if named and has("dedication") {
      align(center,{set par(first-line-indent:0pt);get("dedication")})
      pagebreak(weak:true)
    }
    if named and has("acknowledgements") {
      heading(level:1,numbering:none,outlined:false,tr([الشكر والتقدير],[ACKNOWLEDGMENTS]))
      get("acknowledgements")
      pagebreak(weak:true)
    }
    let abs(ks,now-ar)=if ks.any(has) {
      {
        set text(lang:if now-ar {"ar"} else {"en"},dir:if now-ar {rtl} else {ltr})
        set align(if now-ar {right} else {left})
        heading(level:1,numbering:none,if now-ar {[الملخص]} else {[ABSTRACT]})
        align(center,{
          set par(first-line-indent:0pt)
          let ti=if now-ar {titlear} else {titleen}
          if ti not in (none,[], "") {block(ti)}
          let au=if now-ar {authorar} else {authoren}
          if au!="" {block(au)}
          if val("year_g")!="" or val("year_h")!="" {block(year())}
        })
        ks.filter(has).map(get).join(parbreak())
      }
      pagebreak(weak:true)
    }
    if has("body") {
      heading(level:1,numbering:none,outlined:false,tr([الفهرس],[CONTENTS]))
      {set par(first-line-indent:0pt,justify:false);outline(title:none,depth:4,indent:12pt)}
      pagebreak(weak:true)
    }
    if has("abbreviations") {
      heading(level:1,numbering:none,tr([قائمة الاختصارات],[ABBREVIATIONS]))
      get("abbreviations")
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0 {
      heading(level:1,numbering:none,tr([قائمة الأشكال],[LIST OF FIGURES]))
      {set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:image,outlined:true))}
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0 {
      heading(level:1,numbering:none,tr([قائمة الجداول],[LIST OF TABLES]))
      {set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:table,outlined:true))}
      pagebreak(weak:true)
    }
    abs(("abstract",if ar {"abstract-ar"} else {"abstract-en"}),ar)
    if ar {abs(("abstract-en",),false)}
    counter(page).update(1)
    set page(numbering:"1",header:context align(right,counter(page).display()),footer:none)
    show heading.where(level:2):set text(size:12pt)
    show heading.where(level:2):set align(tr(right,left))
    set figure(numbering:"1",gap:5pt)
    show figure:set block(above:12pt,below:12pt)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show figure.caption:set align(tr(right,left))
    show figure.caption:set block(width:100%,sticky:true)
    set table(inset:3pt,align:tr(right,left)+top)
    show table.cell:set text(size:12pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
    set math.equation(numbering:"(1)",number-align:right)
    if has("body") {get("body")}
    if has("appendix") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([الملاحق],[APPENDIX]))
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([ملحق],[Appendix]))
      get("appendix")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      heading(level:1,numbering:none,tr([قائمة المراجع],[REFERENCES]))
      render-bib(get("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:18pt)
    }
    if not ar {
      if has("abstract-ar") {pagebreak(weak:true);abs(("abstract-ar",),true)}
      else {pagebreak(weak:true)}
      cover(true,reverse:true)
    }
  }
}
