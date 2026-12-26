#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ],())
  let arabic=str(get("lang",d:"ar-SA")).starts-with("ar")
  let lang=if arabic{"ar"}else{"en"}
  let L(e,a)=if arabic{a}else{e}
  let visible=not meta.is_blind
  let author=if visible and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=get("degree",d:"masters")=="phd"
  let ar-font=("Traditional Arabic",)+latin-serif
  let fontsize=if arabic{18pt}else{14pt}
  let lead=if arabic{2.7pt}else{10.15pt}
  let full=filled(slot("body")) or filled(slot("abstract")) or filled(slot("bibliography")) or filled(slot("appendix"))
  let degree(a)=if a{if phd{[الدكتوراه]}else{[الماجستير]}}else{if phd{[Ph.D.]}else{[Master's]}}
  let title(a)=if a==arabic{meta.title}else if a{get("title_ar")}else{get("title_en")}
  let name(a)=if not visible{""}else if a==arabic{author}else if a{get("author_ar")}else{get("author_en")}
  let field(k,a)=if a==arabic{get(k)}else if a{get(k+"_ar")}else{get(k+"_en")}
  let margins=(top:25mm,bottom:25mm,left:if arabic{25mm}else{35mm},right:if arabic{35mm}else{25mm})
  let centerline(c,sz,bold:true)=if filled(c){align(center,text(size:sz,top-edge:sz,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},c))}
  let institutional(a)={
    set text(font:if a{ar-font}else{latin-serif},lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},size:if a{18pt}else{14pt},top-edge:if a{18pt}else{14pt},bottom-edge:0pt,weight:"bold")
    set align(if a{right}else{left})
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    if a{[المملكة العربية السعودية];linebreak();[وزارة التعليم العالي];linebreak();[جامعة القصيم]}
    else{[KINGDOM OF SAUDI ARABIA];linebreak();[Ministry of Higher Education];linebreak();[Qassim University]}
    if filled(field("college",a)){linebreak();field("college",a)}
    if filled(field("department",a)){linebreak();field("department",a)}
  }
  let logo=if visible and filled(slot("emblem")){show figure:it=>it.body;block(width:38mm,slot("emblem"))}else{box(width:38mm,height:25mm)}
  let cover(a)={
    let b=if a{18pt}else{14pt}
    set text(font:if a{ar-font}else{latin-serif},lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},size:b)
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    {
      set text(dir:ltr)
      if a{grid(columns:(38mm,1fr),align:(left+top,right+top),column-gutter:10pt,logo,block(width:100%,institutional(true)))}
      else{grid(columns:(1fr,38mm),align:(left+top,right+top),column-gutter:10pt,block(width:100%,institutional(false)),logo)}
    }
    v(1fr)
    centerline(title(a),if a{26pt}else{20pt})
    v(1fr)
    if a{centerline([رسالة مقدمة لاستكمال متطلبات الحصول على درجة #degree(true)#if filled(field("program",a)){[ في #field("program",a)]}],20pt)}
    else{centerline([A Thesis Submitted in Partial Fulfillment of the Requirements for the #degree(false) Degree#if filled(field("program",a)){[ in #field("program",a)]}],14pt)}
    v(1fr)
    if filled(name(a)){centerline(if a{[إعداد]}else{[By]},b);centerline(name(a),b)}
    if visible and filled(get("student_id")){centerline([#get("student_id")],if a{16pt}else{12pt})}
    v(1fr)
    if visible and (filled(field("advisor",a)) or filled(field("co_supervisor",a))){
      centerline(if a{[إشراف]}else{[Supervisor(s)]},b)
      centerline(field("advisor",a),if a{22pt}else{14pt})
      centerline(field("advisor_bio",a),b)
      centerline(field("co_supervisor",a),if a{22pt}else{14pt})
    }
    v(1fr)
    centerline(get("date"),if a{16pt}else{12pt})
  }
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(center,L([Continued],[تابع]));v(5pt)})},repeat-caption:true)
  set document(title:if filled(meta.title){meta.title}else{L([Thesis],[الرسالة العلمية])},author:if filled(author){(author,)}else{()})
  set page(paper:"a4",margin:margins,header:none,footer:none)
  set text(font:if arabic{ar-font}else{latin-serif},lang:lang,size:fontsize)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set footnote(numbering:n=>{
    let notes=query(footnote)
    let anchor=notes.at(n - 1,default:none)
    let index=if anchor==none{n}else{notes.slice(0,n).filter(it=>it.location().page()==anchor.location().page()).len()}
    [(#index)]
  })
  set footnote.entry(separator:line(length:3.5cm,stroke:.5pt),clearance:12pt,gap:6pt)
  show footnote.entry:set text(size:if arabic{14pt}else{12pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  cover(arabic)
  if full{
    pagebreak(weak:true)
    align(center+horizon,text(font:ar-font,lang:"ar",size:36pt,[بسم الله الرحمن الرحيم]))
    let abjad=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    let front-number(n)=if arabic{if n<=abjad.len(){abjad.at(n - 1)}else{str(n)}}else{numbering("i",n)}
    set page(header:context{align(center,move(dx:if arabic{5mm}else{-5mm},text(font:if arabic{ar-font}else{latin-serif},size:12pt,front-number(counter(page).get().first()))))},header-ascent:8mm)
    pagebreak(weak:true)
    let approval()={
      set text(top-edge:if arabic{"bounds"}else{14pt},bottom-edge:if arabic{"bounds"}else{0pt})
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      institutional(arabic)
      v(12pt)
      centerline(title(arabic),if arabic{22pt}else{18pt})
      if filled(author){centerline(L([By],[اسم الباحث / الباحثة]),fontsize);centerline(author,fontsize)}
      v(14pt)
      align(start,strong(L([Recommendation of the Committee:],[تقرير اللجنة:])))
      if arabic{[تمت الموافقة على قبول هذه الرسالة استكمالاً لمتطلبات درجة #degree(true)#if filled(get("program")){[ في #get("program")]}]}
      else{[The Committee has approved this dissertation in partial fulfillment of the requirements for the #degree(false) degree#if filled(get("program")){[ in #get("program")]}]}
      v(14pt)
      align(center,strong(L([Examination and Decision Making Committee],[لجنة المناقشة والحكم على الرسالة])))
      v(5pt)
      let roles=if arabic{([المشرف الرئيس],[المشرف المساعد],[المناقش الخارجي],[المناقش الداخلي],[المناقش الداخلي])}else{([Advisor],[Co-advisor],[External Examiner],[Internal Examiner],[Internal Examiner])}
      let rows=if visible{str(get("committee")).split("\n")}else{()}
      set text(size:if arabic{14pt}else{12pt},top-edge:if arabic{"bounds"}else{12pt},bottom-edge:if arabic{"bounds"}else{0pt})
      grid(columns:(23mm,1.6fr,1fr,1fr,24mm),stroke:.5pt,inset:(x:4pt,top:5pt,bottom:8pt),align:start+top,
        ..(if arabic{([أعضاء اللجنة],[الاسم],[المرتبة العلمية],[التخصص],[التوقيع])}else{([Committee Members],[Name],[Academic Degree],[Specialization],[Signature])}).map(strong),
        ..roles.enumerate().map(((i,role))=>{
          let fields=rows.at(i,default:"").split(regex("[ \t]*\\|[ \t]*"))
          let n=fields.at(0,default:"")
          (role,if filled(n){n}else if visible and i==0{get("advisor")}else if visible and i==1{get("co_supervisor")}else{""},fields.at(1,default:""),fields.at(2,default:""),box(height:12mm))
        }).flatten()
      )
      v(12pt)
      centerline(if visible{get("approved")}else{""},if arabic{14pt}else{12pt})
    }
    approval()
    let frontpage(h,c)={
      pagebreak(weak:true)
      align(center,text(size:if arabic{22pt}else{18pt},weight:"bold",h))
      v(12pt)
      c
    }
    if visible and filled(slot("acknowledgements")){frontpage(L([ACKNOWLEDGMENT],[شكر وتقدير]),slot("acknowledgements"))}
    if filled(slot("abstract")) or filled(title(arabic)){
      pagebreak(weak:true)
      centerline(title(arabic),if arabic{22pt}else{18pt})
      if filled(author){centerline(L([By],[اسم الباحث / الباحثة]),fontsize);centerline(author,fontsize)}
      v(12pt)
      align(center,text(size:if arabic{22pt}else{18pt},weight:"bold",L([Abstract],[ملخص الرسالة])))
      v(8pt)
      set text(top-edge:if arabic{"bounds"}else{14pt},bottom-edge:if arabic{"bounds"}else{0pt})
      set par(first-line-indent:(amount:if arabic{18pt}else{21pt},all:true),justify:true,leading:if arabic{2.7pt}else{2.1pt},spacing:if arabic{2.7pt}else{2.1pt})
      slot("abstract")
    }
    if not arabic{
      context{
        if query(heading.where(outlined:true)).len()>0{frontpage([Table of Contents],outline(title:none,depth:4))}
        if query(figure.where(kind:table)).len()>0{frontpage([List of Tables],outline(title:none,target:figure.where(kind:table)))}
        if query(figure.where(kind:image)).len()>0{frontpage([List of Figures],outline(title:none,target:figure.where(kind:image)))}
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(header:if full{context{
    let pg=here().page()
    let starts=query(heading.where(level:1)).any(h=>h.location().page()==pg)
    if not starts{align(center,move(dx:if arabic{5mm}else{-5mm},text(font:if arabic{ar-font}else{latin-serif},size:12pt,counter(page).display("1"))))}
  }}else{none},header-ascent:8mm,numbering:if full{"1"}else{none})
  set text(font:if arabic{ar-font}else{latin-serif},lang:lang,size:fontsize,top-edge:if arabic{"bounds"}else{fontsize},bottom-edge:if arabic{"bounds"}else{0pt})
  set par(first-line-indent:(amount:if arabic{18pt}else{21pt},all:true),justify:true,leading:lead,spacing:lead)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(weight:"bold",size:if arabic{20pt}else{16pt})
  show heading.where(level:1):set text(size:if arabic{24pt}else{20pt})
  show heading:set block(above:if arabic{12pt}else{16pt},below:lead,sticky:true)
  show heading.where(level:1):h=>{
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    block(width:100%,below:if h.numbering==none{lead}else if arabic{6pt}else{3cm},sticky:true,align(center,h))
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:8pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
  show figure.caption:set text(size:if arabic{16pt}else{12pt})
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(inset:(x:4pt,top:4pt,bottom:8pt),align:start+top)
  show table:set text(size:if arabic{16pt}else{12pt})
  show table:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  counter(heading).update(0)
  slot("body")
  if filled(slot("bibliography")) or filled(get("electronic_references")){
    pagebreak(weak:true)
    heading(numbering:none,L([References],[قائمة المصادر والمراجع]))
    let es=slots.bib_entries
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    if es.len()>0 and es.all(e=>e.label==none) and es.any(e=>e.lang=="ar") and es.any(e=>e.lang!="ar"){
      heading(level:2,numbering:none,L([Arabic References],[المراجع العربية]))
      slot("bib_manual")
      oni-bib-default(mode:"hanging",hanging-indent:21pt,leading:2pt,entry-spacing:2pt,entries:es.filter(e=>e.lang=="ar"))
      heading(level:2,numbering:none,L([Other References],[المراجع الأجنبية]))
      oni-bib-default(mode:"hanging",hanging-indent:21pt,leading:2pt,entry-spacing:9pt,entries:es.filter(e=>e.lang!="ar"))
    }else{render-bib(slot("bibliography"),hanging-indent:21pt,leading:2pt,entry-spacing:if arabic{2pt}else{9pt})}
    if filled(get("electronic_references")){heading(level:2,numbering:none,L([Electronic Sources],[المراجع الإلكترونية]));get("electronic_references")}
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:L([Appendix],[ملحق]))
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    slot("appendix")
  }
  if full and arabic{
    let list(h,c)={pagebreak(weak:true);align(center,strong(h));v(12pt);c}
    context{
      if query(figure.where(kind:image)).len()>0{list([فهرس الأشكال],outline(title:none,target:figure.where(kind:image)))}
      if query(figure.where(kind:table)).len()>0{list([فهرس الجداول],outline(title:none,target:figure.where(kind:table)))}
      if query(heading.where(outlined:true)).len()>0{list([فهرس المحتويات],outline(title:none,depth:4))}
    }
  }
  if full and filled(title(not arabic)){
    pagebreak(weak:true)
    set page(header:none,footer:none,numbering:none,margin:(top:25mm,bottom:25mm,left:if arabic{35mm}else{25mm},right:if arabic{25mm}else{35mm}))
    cover(not arabic)
  }
}
