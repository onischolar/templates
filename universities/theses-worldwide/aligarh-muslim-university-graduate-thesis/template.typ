#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let val(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let isfilled(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let supervisors = if named{(val("supervisor"),val("co_supervisor"),val("co_supervisor2")).filter(isfilled)}else{()}
  let title = meta.title
  let dept = val("department")
  let subject = val("subject")
  let lng = str(meta.at("lang",default:"en")).split("-").first()
  let native = if lng in ("en","hi","ur","ar","fa","sa","bn","ml","ta","te","kn","mr","pa","gu","or"){lng}else{"en"}
  let rtl-language = native in ("ur","ar","fa")
  let tr(en,hi,ur,ar) = if native=="hi"{hi}else if native=="ur"{ur}else if native=="ar"{ar}else{en}
  let have = isfilled(slot("body")) or isfilled(slot("abstract")) or isfilled(slot("bibliography")) or isfilled(slot("appendix"))
  set document(title:if isfilled(title){title}else{[PhD Thesis]},author:if isfilled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,header:none,footer:none,footer-descent:13pt)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:8.7pt,spacing:8.7pt)
  let centered(body,size:12pt,bold:false) = align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  {
    set page(margin:(left:1in,right:1in,top:1in,bottom:1in))
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    if val("emblem",default:"show")=="show" and isfilled(slot("emblem")){
      show figure:it=>it.body
      align(center,block(width:30mm,slot("emblem")))
      v(4mm)
    }
    v(8mm)
    centered(text(lang:native,upper(title)),size:19pt,bold:true)
    if native!="en" and isfilled(val("title_en")){centered(val("title_en"),size:14pt,bold:true)}
    v(1fr)
    centered([THESIS],size:16pt,bold:true)
    centered([SUBMITTED FOR THE AWARD OF THE DEGREE OF],size:14pt,bold:true)
    centered([Doctor of Philosophy],size:21pt,bold:true)
    if isfilled(subject){centered([IN],size:14pt,bold:true);centered(subject,size:16pt,bold:true)}
    v(1fr)
    if isfilled(candidate){centered([By],size:12pt,bold:true);centered(upper(candidate),size:15pt,bold:true)}
    if supervisors.len()>0{
      v(8mm)
      centered([UNDER THE SUPERVISION OF],size:12pt,bold:true)
      for a in supervisors{centered(a,size:14pt,bold:true)}
    }
    v(1fr)
    if isfilled(dept){centered(upper(dept),size:14pt,bold:true)}
    centered([ALIGARH MUSLIM UNIVERSITY],size:14pt,bold:true)
    centered([ALIGARH–202002 (INDIA)],size:14pt,bold:true)
    if isfilled(val("year")){centered(val("year"),size:15pt,bold:true)}
  }
  let signature(person,role) = {
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(right,[#line(length:46mm,stroke:.5pt) #linebreak() #strong(role) #if isfilled(person){linebreak();person}])
  }
  let english-form(n,heading-text) = {
    pagebreak(weak:true)
    centered(underline([ANNEXURE-#n]),size:14pt,bold:true)
    v(7mm)
    centered(heading-text,size:14pt,bold:true)
    v(5mm)
  }
  if named and isfilled(slot("dedication")){
    pagebreak(weak:true)
    align(center+horizon,text(lang:native,slot("dedication")))
  }
  if named and isfilled(candidate){
    english-form("I",[CANDIDATE’S DECLARATION])
    if isfilled(slot("declaration")){slot("declaration")}else{
      [I, #candidate#if isfilled(val("enrollment")){[ (Enrolment No. #val("enrollment"))]}, research scholar#if isfilled(dept){[ of #dept]}, certify that the research embodied in #if isfilled(title){[the thesis entitled #strong(title)]}else{[this thesis]} is my original work#if supervisors.len()>0{[ under the guidance of #supervisors.join([; ])]} at Aligarh Muslim University, Aligarh. The work has not been submitted for any other degree or diploma.]
      parbreak()
      [I have appropriately acknowledged and cited all sources used in this thesis, including relevant text, data and results from earlier research.]
    }
    v(10mm)
    grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,
      if isfilled(val("sign_date")){[Date: #val("sign_date")]}else{[Date: #line(length:35mm,stroke:.4pt)]},
      signature(candidate,[Signature of the candidate]))
    line(length:100%,stroke:.4pt)
    v(5mm)
    centered([Certificate from the Supervisor],size:13pt,bold:true)
    if isfilled(slot("certificate")){slot("certificate")}else{[This is to certify that the above statement by the candidate is correct to the best of my knowledge and that this thesis is the candidate’s original work.]}
    v(12mm)
    let people = if supervisors.len()>0{supervisors}else{("",)}
    for a in people{signature(a,[Signature of the Supervisor]);v(5mm)}
    if isfilled(val("supervisor_details")){align(right,val("supervisor_details"))}
    signature(val("chair"),[Signature of the Chairperson of the Department with seal])
    english-form("II",if val("coursework",default:"applicable")=="applicable"{[COURSE WORK / COMPREHENSIVE EXAMINATION / PRE-SUBMISSION SEMINAR COMPLETION CERTIFICATE]}else{[PRE-SUBMISSION SEMINAR COMPLETION CERTIFICATE]})
    if isfilled(slot("coursework_certificate")){slot("coursework_certificate")}else{
      [This is to certify that #candidate#if isfilled(dept){[, research scholar of #dept]}, has completed the #if val("coursework",default:"applicable")=="applicable"{[course work / comprehensive examination and ]}pre-submission seminar requirements forming part of the Ph.D. programme.]
    }
    v(16mm)
    grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,
      if isfilled(val("sign_date")){[Dated: #val("sign_date")]}else{[Dated: #line(length:35mm,stroke:.4pt)]},
      signature(val("chair"),[Signature of the Chairperson]))
    english-form("III",[COPYRIGHT TRANSFER CERTIFICATE])
    grid(columns:(36mm,1fr),row-gutter:10mm,column-gutter:4mm,align:left+top,
      strong[Title of the Thesis:],title,
      strong[Candidate’s Name:],candidate)
    v(14mm)
    centered(underline([Copyright Transfer]),size:12pt,bold:true)
    if isfilled(slot("copyright")){slot("copyright")}else{
      [The undersigned assigns to Aligarh Muslim University, Aligarh, the copyright that may exist in the above thesis submitted for the award of the Ph.D. degree.]
    }
    v(16mm)
    signature(candidate,[Signature of the Candidate])
    v(15mm)
    [#strong[Note:] The author may reproduce material for personal use when the source and the University’s copyright notice are acknowledged.]
  }
  set text(lang:native,dir:if rtl-language{rtl}else{ltr})
  set heading(numbering:none)
  show heading:set text(size:14pt,top-edge:12pt,weight:"bold")
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  let front(label,body,outlined:false) = {
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:outlined,label)
      body
    }
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  if have{pagebreak(weak:true);counter(page).update(1)}
  set page(numbering:if have{"i"}else{none},footer:if have{folio("i")}else{none})
  if isfilled(slot("abstract")){
    front(tr([ABSTRACT],[सारांश],[خلاصہ],[الملخص]),{
      slot("abstract")
      if isfilled(meta.keywords){parbreak();[#strong(tr([Keywords:],[मुख्य शब्द:],[کلیدی الفاظ:],[الكلمات المفتاحية:])) #meta.keywords]}
    },outlined:true)
  }
  if native!="en" and isfilled(slot("abstract_en")){
    set text(lang:"en",dir:ltr)
    front([ABSTRACT],slot("abstract_en"),outlined:true)
  }
  if named and isfilled(slot("acknowledgements")){front(tr([ACKNOWLEDGMENT],[आभार],[اظہار تشکر],[الشكر والتقدير]),slot("acknowledgements"),outlined:true)}
  if have{
    context{
      if query(heading.where(outlined:true)).len()>0{
        front(tr([TABLE OF CONTENTS],[विषय-सूची],[فہرست],[فهرس المحتويات]),{
          show outline.entry.where(level:1):set text(weight:"bold")
          outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em)
        })
      }
      if query(figure.where(kind:table)).len()>0{front(tr([LIST OF TABLES],[तालिकाओं की सूची],[فہرست جداول],[قائمة الجداول]),outline(title:none,target:figure.where(kind:table)),outlined:true)}
      if query(figure.where(kind:image)).len()>0{front(tr([LIST OF FIGURES],[चित्रों की सूची],[فہرست اشکال],[قائمة الأشكال]),outline(title:none,target:figure.where(kind:image)),outlined:true)}
    }
    if isfilled(slot("abbreviations")) or isfilled(slot("symbols")){
      front(tr([ABBREVIATIONS],[संक्षिप्ताक्षर],[مخففات],[قائمة الاختصارات]),{
        if isfilled(slot("abbreviations")){slot("abbreviations")}
        if isfilled(slot("symbols")){parbreak();slot("symbols")}
      },outlined:true)
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  let header = context {
    set text(size:10pt,style:"italic")
    let previous = query(heading.where(level:1,outlined:true)).filter(h=>h.location().page()<=here().page())
    if previous.len()>0{
      let h=previous.last()
      if h.location().page()!=here().page(){
        let appendix = h.numbering=="A.1.1"
        let index = counter(heading).at(h.location()).first()
        grid(columns:(auto,1fr),column-gutter:8pt,align:start+top,
          if h.numbering!=none{
            if appendix{[#tr([Appendix],[परिशिष्ट],[ضمیمہ],[الملحق]) #numbering("A",index)]}
            else{[#tr([Chapter],[अध्याय],[باب],[الفصل]) #index]}
          }else{[]},align(end,h.body))
        line(length:100%,stroke:.5pt)
      }
    }
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none},header:if have{header}else{none})
  set par(first-line-indent:0pt,justify:true,leading:8.7pt,spacing:15pt)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:if native in ("hi","sa","mr"){11pt}else{8pt})
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure(supplement:tr([Table],[तालिका],[جدول],[جدول]))
  show figure.where(kind:image):set figure(supplement:tr([Figure],[चित्र],[شکل],[شكل]))
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(align:start+top,inset:(x:5pt,y:4pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(above:24pt,below:6pt,sticky:true)
  let chapter(it,appendix:false) = {
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    centered([#if appendix{tr([Appendix],[परिशिष्ट],[ضمیمہ],[الملحق])}else{tr([Chapter],[अध्याय],[باب],[الفصل])} #counter(heading).display(if appendix{"A"}else{"1"})],size:14pt,bold:true)
    v(6pt)
    centered(upper(it.body),size:14pt,bold:true)
  }
  if isfilled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if isfilled(slot("bibliography")){
    front(tr([REFERENCES],[संदर्भ ग्रंथ],[حوالہ جات],[المراجع]),{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      render-bib(slot("bibliography"),hanging-indent:18pt)
    },outlined:true)
  }
  if isfilled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[परिशिष्ट],[ضمیمہ],[الملحق]))
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it,appendix:true)
    slot("appendix")
  }
  if named and isfilled(slot("publications")){front(tr([PUBLICATIONS],[प्रकाशन],[اشاعتیں],[المنشورات]),slot("publications"),outlined:true)}
}
