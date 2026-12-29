#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let valid(c)=c not in (none,"",[],[ ],())
  let combined(a,b)=if valid(a) and valid(b) and a!=b{a+parbreak()+b}else if valid(a){a}else{b}
  let ar=str(get("lang",d:"ar-SA")).starts-with("ar")
  let L(e,a)=if ar{a}else{e}
  let lang=L("en","ar")
  let fontsize=L(14pt,16pt)
  let afont=("Traditional Arabic",)+latin-serif
  let font=L(latin-serif,afont)
  let edu=get("profile",d:"university")=="education"
  let phd=get("degree",d:"masters")=="phd"
  let visible=not meta.is_blind
  let author=if visible and meta.authors.len()>0{meta.authors.first().name}else{""}
  let binding=get("cover_style",d:"binding")=="binding"
  let degree=L(if phd{[Doctorate]}else{[Master’s]},if phd{[الدكتوراه]}else{[الماجستير]})
  let full= (
    valid(slot("body")) or valid(slot("abstract")) or valid(slot("appendix")) or valid(slot("bibliography")) or valid(slot("vita"))
    or valid(slot("abstract_ar"))
    or valid(slot("abstract_en"))
    or valid(slot("abbreviations"))
    or valid(slot("bib_manual"))
    or (not meta.is_blind and (valid(slot("dedication")) or valid(slot("acknowledgements"))))
  )
  let margins=(top:25mm,bottom:25mm,left:L(35mm,25mm),right:L(25mm,35mm))
  let centered(c,s,b:true)=if valid(c){align(center,text(size:s,top-edge:if ar{"bounds"}else{s},bottom-edge:if ar{"bounds"}else{0pt},weight:if b{"bold"}else{"regular"},[#c]))}
  let institutional()={
    set align(right)
    set text(size:16pt,weight:"bold",top-edge:"bounds",bottom-edge:"bounds")
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
    L([Kingdom of Saudi Arabia],[المملكة العربية السعودية]);linebreak()
    L([Ministry of Education],[وزارة التعليم]);linebreak()
    L([King Faisal University],[جامعة الملك فيصل])
    if valid(get("college")){linebreak();get("college")}
    if valid(get("department")){linebreak();get("department")}
  }
  let emblem=if visible and valid(slot("emblem")){show figure:it=>it.body;block(width:36mm,slot("emblem"))}else{box(width:36mm,height:25mm)}
  let cover(outer)={
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    if outer and binding{set text(fill:rgb("#E5C66D"));{
      set text(dir:ltr)
      grid(columns:(36mm,1fr),column-gutter:12pt,align:(left+top,right+top),emblem,block(width:100%,{set text(lang:lang,dir:if ar{rtl}else{ltr});institutional()}))
    }}else{
      set text(dir:ltr)
      grid(columns:(36mm,1fr),column-gutter:12pt,align:(left+top,right+top),emblem,block(width:100%,{set text(lang:lang,dir:if ar{rtl}else{ltr});institutional()}))
    }
    v(1fr)
    {
      set text(fill:if outer and binding{rgb("#E5C66D")}else{black})
      centered(meta.title,24pt)
      v(1fr)
      centered(L([A thesis submitted in partial fulfilment of the requirements for the #degree degree#if valid(get("program")){[ in #get("program")]}],[قدمت هذه الرسالة استكمالاً لمتطلبات الحصول على درجة #degree#if valid(get("program")){[ في تخصص #get("program")]}]),18pt)
      if valid(get("department")){centered(get("department"),16pt)}
      if valid(get("college")){centered(get("college"),16pt)}
      v(1fr)
      if valid(author){centered(L([By],[إعداد]),16pt);centered(author,20pt)}
      if not outer or edu{
        v(1fr)
        if visible and (valid(get("advisor")) or valid(get("co_supervisor"))){
          centered(L([Supervised by],[إشراف]),16pt)
          centered(get("advisor"),18pt)
          centered(get("advisor_bio"),16pt)
          centered(get("co_supervisor"),18pt)
        }
      }
      v(1fr)
      centered(get("date"),16pt)
      v(15mm)
    }
  }
  set page(paper:"a4",margin:margins,header:none,footer:none,fill:if binding{if phd{black}else{rgb("#3C482A")}}else{white})
  set text(font:font,lang:lang,size:fontsize,top-edge:"bounds",bottom-edge:"bounds")
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set document(title:if valid(meta.title){meta.title}else{L([Thesis],[رسالة علمية])},author:if valid(author){(author,)}else{()})
  cover(true)
  if full{
    pagebreak(weak:true)
    set page(fill:white)
    cover(false)
    if edu{
      pagebreak(weak:true)
      align(center+horizon,text(font:afont,lang:"ar",size:26pt,weight:"bold",[بسم الله الرحمن الرحيم]))
    }
    pagebreak(weak:true)
    {
      set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
      centered(L([Thesis Approval],[إجازة الرسالة العلمية]),22pt)
      v(15pt)
      centered(meta.title,20pt)
      if valid(author){centered(author,18pt)}
      v(16pt)
      if visible and valid(get("advisor")){centered(L([Supervisor],[المشرف الرئيس]),16pt);centered(get("advisor"),16pt)}
      if visible and valid(get("co_supervisor")){centered(L([Co-supervisor],[المشرف المشارك]),16pt);centered(get("co_supervisor"),16pt)}
      v(16pt)
      if visible and valid(get("approved")){L([This thesis was defended and approved on #get("approved").],[نوقشت هذه الرسالة بتاريخ #get("approved") وتم إجازتها.])}else{L([Defense and approval date:],[تاريخ المناقشة والإجازة:])}
      v(18pt)
      align(center,strong(L([Examination Committee],[لجنة المناقشة والحكم على الرسالة])))
      let rows=if visible{str(get("committee")).split("\n").filter(x=>x!="")}else{()}
      grid(columns:(2fr,1.4fr,28mm),stroke:.5pt,inset:(x:4pt,top:5pt,bottom:8pt),align:start+top,
        ..L(([Name],[Role / rank],[Signature]),([الاسم],[الصفة والرتبة],[التوقيع])).map(strong),
        ..range(calc.max(3,rows.len())).map(i=>{
          let fields=rows.at(i,default:"").split(regex("[ \t]*\\|[ \t]*"))
          (fields.at(0,default:""),fields.at(1,default:""),box(height:12mm))
        }).flatten()
      )
    }
    if visible and valid(slot("declaration")){pagebreak(weak:true);centered(L([Declaration],[الإقرار]),20pt);v(12pt);slot("declaration")}
    if valid(slot("copyright")){pagebreak(weak:true);centered(L([Copyright],[حقوق الطبع والنشر]),20pt);v(12pt);slot("copyright")}
    let abjad=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    let frontnum(n)=if ar{abjad.at(n - 1,default:str(n))}else{numbering("i",n)}
    if edu{pagebreak(weak:true);counter(page).update(1)}
    set page(numbering:if edu{frontnum}else{none},footer:if edu{context{align(center,move(dx:L(-5mm,5mm),text(size:18pt,frontnum(counter(page).get().first()))))}}else{none},footer-descent:8mm)
    let front(h,c)={
      pagebreak(weak:true)
      heading(numbering:none,outlined:edu,h)
      v(8pt)
      c
    }
    show heading:set text(weight:"bold",size:L(16pt,20pt))
    show heading:set align(center)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    if visible and valid(slot("dedication")){front(L([Dedication],[الإهداء]),slot("dedication"))}
    if visible and valid(slot("acknowledgements")){front(L([Acknowledgements],[الشكر والتقدير]),slot("acknowledgements"))}
    let abstract(a,c)={
      set text(font:if a{afont}else{latin-serif},lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},size:if a{14pt}else{12pt},top-edge:"bounds",bottom-edge:"bounds")
      set align(start)
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      let title=if a==ar{meta.title}else if a{get("title_ar")}else{get("title_en")}
      let nm=if not visible{""}else if a==ar{author}else if a{get("author_ar")}else{get("author_en")}
      if valid(title){strong(title);linebreak()}
      if valid(nm){strong(nm);linebreak()}
      c
      if a==ar and valid(meta.at("keywords",default:"")){v(10pt);meta.keywords}
    }
    if ar{
      let primary=combined(slot("abstract"),slot("abstract_ar"))
      if valid(primary){front([المستخلص],abstract(true,primary))}
      if valid(slot("abstract_en")){front([Abstract],abstract(false,slot("abstract_en")))}
    }else{
      if valid(slot("abstract_ar")){front([المستخلص],abstract(true,slot("abstract_ar")))}
      let primary=combined(slot("abstract"),slot("abstract_en"))
      if valid(primary){front([Abstract],abstract(false,primary))}
    }
    context{if query(heading.where(outlined:true)).len()>0{front(L([Table of Contents],[فهرس المحتويات]),outline(title:none,depth:4))}}
    context{
      if query(figure.where(kind:table)).len()>0{front(L([List of Tables],[فهرس الجداول]),outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{front(L([List of Figures],[فهرس الأشكال]),outline(title:none,target:figure.where(kind:image)))}
    }
    if edu and valid(slot("appendix")){front(L([List of Appendices],[فهرس الملاحق]),outline(title:none,target:heading.where(level:1,supplement:L([Appendix],[ملحق])),depth:1))}
    if valid(slot("abbreviations")){front(L([List of Abbreviations],[قائمة الرموز والاختصارات]),slot("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(fill:white,numbering:if full{"1"}else{none},footer:if full{context{align(center,move(dx:L(-5mm,5mm),text(size:L(14pt,18pt),counter(page).display("1"))))}}else{none},footer-descent:8mm)
  show:oni-academic-defaults
  set text(font:font,lang:lang,size:fontsize,top-edge:if ar{"bounds"}else{fontsize},bottom-edge:if ar{"bounds"}else{0pt})
  let lead=L(2.1pt,3pt)
  set par(first-line-indent:(amount:10mm,all:true),justify:true,leading:lead,spacing:lead)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:L(16pt,18pt))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:L(10pt,11pt),below:lead,sticky:true)
  show heading.where(level:1):set text(size:L(18pt,20pt))
  show heading.where(level:1):h=>{
    pagebreak(weak:true)
    if edu{counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)}
    if edu and h.numbering!=none{align(center+horizon,h);pagebreak(weak:true)}
    else{align(center,h)}
  }
  let chapter-index(n)=if ar{numbering("1-1",n,counter(heading).get().first())}else{numbering("1-1",counter(heading).get().first(),n)}
  set figure(gap:8pt,numbering:if edu{n=>text(dir:ltr,chapter-index(n))}else{"1"})
  set math.equation(numbering:if edu{n=>text(dir:ltr,[(#chapter-index(n))])}else{"(1)"})
  set table(stroke:.5pt,inset:(x:4pt,top:4pt,bottom:8pt),align:start+top)
  show table:set text(size:L(12pt,14pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:L(12pt,14pt),weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  counter(heading).update(0)
  slot("body")
  if valid(slot("bibliography")){
    heading(numbering:none,L([References],[المراجع]))
    let es=slots.bib_entries
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    if edu and es.len()>0 and es.all(e=>e.label==none) and es.any(e=>e.lang=="ar") and es.any(e=>e.lang!="ar"){
      heading(level:2,numbering:none,L([Arabic References],[المراجع العربية]))
      slot("bib_manual")
      oni-bib-default(mode:"hanging",hanging-indent:10mm,leading:3pt,entry-spacing:8pt,entries:es.filter(e=>e.lang=="ar"))
      heading(level:2,numbering:none,L([Other References],[المراجع الأجنبية]))
      oni-bib-default(mode:"hanging",hanging-indent:10mm,leading:3pt,entry-spacing:8pt,entries:es.filter(e=>e.lang!="ar"))
    }else{render-bib(slot("bibliography"),hanging-indent:10mm,leading:3pt,entry-spacing:8pt)}
  }
  if valid(slot("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:L([Appendix],[ملحق]))
    set figure(numbering:if edu{n=>[#counter(heading).display("A")-#n]}else{"1"})
    set math.equation(numbering:if edu{n=>[(#counter(heading).display("A")-#n)]}else{"(1)"})
    slot("appendix")
  }
  if full and edu and ar and valid(get("title_en")){
    pagebreak(weak:true)
    set text(font:latin-serif,lang:"en",dir:ltr)
    set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:5pt)
    align(center,text(size:24pt,weight:"bold",hyphenate:false,get("title_en")))
    v(18pt)
    if visible and valid(get("author_en")){align(center,strong(get("author_en")))}
    v(18pt)
    align(center,[A thesis submitted in partial fulfilment of the requirements for the #if phd{[Doctorate]}else{[Master’s]} degree.])
  }
  if visible and valid(slot("vita")){
    heading(numbering:none,supplement:auto,L([Curriculum Vitae],[السيرة الذاتية]))
    slot("vita")
  }
}
