#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  let val(k,default:"")=meta.at(k,default:default)
  let slot(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let title=meta.title
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let reg=if named{val("registration")}else{""}
  let guide=if named{val("supervisor")}else{""}
  let co=if named{val("co_supervisor")}else{""}
  let area=val("discipline")
  let dept=val("department")
  let school=val("school")
  let lng=str(meta.at("lang",default:"en")).split("-").first()
  let native=if lng==""{"en"}else{lng}
  let right-to-left=native in ("ar","ur","fa")
  let have=filled(slot("body")) or filled(slot("abstract")) or filled(slot("appendix")) or filled(slot("bibliography"))
  let continuation=(en:[(Continued)],hi:[(जारी)],te:[(కొనసాగింపు)],ur:[(جاری)]).at(native,default:[(Continued)])
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,continuation);v(if native in ("hi","te"){8pt}else{4pt})})},repeat-caption:true)
  set document(title:if filled(title){title}else{[PhD Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:25.4mm,right:25.4mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:11pt,bottom-edge:0pt,dir:ltr,hyphenate:false)
  set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let centered(b,size:11pt,bold:false)=align(center,text(size:size,weight:if bold{"bold"}else{"regular"},b))
  let emblem(width)={
    if val("emblem",default:"show")=="show" and filled(slot("emblem")){
      show figure:it=>it.body
      align(center,block(width:width,slot("emblem")))
    }
  }
  let native-title=if native=="en"{title}else{text(lang:native,dir:if right-to-left{rtl}else{ltr},title)}
  let cover()={
    v(20mm)
    centered(native-title,size:14pt,bold:true)
    v(1fr)
    centered([A thesis submitted#if filled(val("year")){[ during #val("year")]} to the University of Hyderabad])
    centered([in partial fulfillment of the award of a Ph.D. degree#if filled(area){[ in #area]}])
    v(14mm)
    if filled(candidate){
      centered([by])
      v(10mm)
      centered(candidate,bold:true,size:12pt)
    }
    v(1fr)
    if val("emblem",default:"show")=="show" and filled(slot("emblem")){emblem(26mm);v(9mm)}
    v(1fr)
    if filled(dept){align(left,[Department/Centre: #dept]);parbreak()}
    if filled(school){align(left,[School: #school])}
    v(16mm)
    centered([University of Hyderabad])
    centered([(P.O.) Central University,])
    centered([Gachibowli, Hyderabad – 500 046])
    centered([Telangana])
    centered([India])
    v(11mm)
  }
  cover()
  let frontmatter=have or filled(candidate)
  if frontmatter{
    pagebreak(weak:true)
    cover()
    pagebreak(weak:true)
    counter(page).update(1)
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  set page(numbering:if frontmatter{"i"}else{none},footer:if frontmatter{folio("i")}else{none})
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold",top-edge:11pt)
  show heading:set block(above:5pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  let front(label,b,outlined:true,first:false)={
    if not first{pagebreak(weak:true)}
    {
      show heading.where(level:1):set align(center)
      heading(numbering:none,outlined:outlined,label)
      parbreak()
      b
    }
  }
  let signature(name,role)={
    set par(leading:4pt,spacing:4pt,justify:false)
    align(center,{
      line(length:42mm,stroke:.5pt)
      linebreak()
      strong(role)
      if filled(name){linebreak();name}
    })
  }
  if named and filled(candidate){
    emblem(21mm)
    front(underline[CERTIFICATE],{
      set text(size:11pt,top-edge:11pt,lang:"en",dir:ltr)
      set par(first-line-indent:0pt,leading:3pt,spacing:5pt,justify:true)
      v(10mm)
      if filled(slot("certificate")){slot("certificate")}else{
        [This is to certify that #if filled(title){[the thesis entitled “#native-title”]}else{[this thesis]}, submitted by #candidate#if filled(reg){[ bearing Registration Number #reg]}, in partial fulfillment of the requirements for the award of Doctor of Philosophy#if filled(school){[ in #school]}, is a bona fide work carried out under my supervision and guidance.]
        parbreak()
        v(8mm)
        strong[This thesis is free from plagiarism and has not been submitted previously in whole or in part to this or another University or Institution for the award of any degree or diploma.]
        parbreak()
        if filled(slot("publications")){
          v(5mm)
          [The student has the following publication(s) before submission of the thesis and has provided the relevant evidence:]
          parbreak()
          slot("publications")
        }
        if filled(slot("conferences")){
          v(4mm)
          [Conference presentations:]
          parbreak()
          slot("conferences")
        }
        if filled(slot("coursework")){
          v(4mm)
          if val("course_mode",default:"completed")=="exempted"{
            [The student was exempted from doctoral coursework on the recommendation of the Research Advisory Committee, based on the following completed courses:]
          }else{
            [The student has passed the following courses towards fulfillment of the coursework requirement for the Ph.D.:]
          }
          parbreak()
          slot("coursework")
        }
      }
      v(16mm)
      grid(columns:(1fr,1fr,1fr),column-gutter:4mm,align:left+top,
        signature(if filled(co){[#guide#if filled(guide){[ and ]}#co]}else{guide},[Supervisor(s)]),
        signature(val("head"),[Head of the Department]),
        signature(val("dean"),[Dean of School]))
    },first:true)
    front([DECLARATION],{
      set text(size:11pt,top-edge:11pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:true)
      if filled(slot("declaration")){slot("declaration")}else{
        [I, #candidate, declare that #if filled(title){[this thesis entitled “#native-title”]}else{[this thesis]}, submitted by me#if filled(guide){[ under the guidance and supervision of #guide#if filled(co){[ and #co]}]}, is a bona fide research work not previously submitted in part or in full to this or any other University or Institution for the award of a degree or diploma. I agree to deposit it in Shodhganga/INFLIBNET. A plagiarism report from the University Librarian accompanies this thesis.]
      }
      v(14mm)
      grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,
        [Date: #val("date")],
        {
          [Name: #candidate]
          parbreak()
          [Signature of the Student:]
          linebreak()
          line(length:45mm,stroke:.5pt)
          parbreak()
          if filled(reg){[Regd. No.: #reg]}
        })
    })
    front([SDG Page],{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      v(12mm)
      [Thesis Title: #native-title]
      parbreak()
      if filled(reg){[Student Regd. No.: #reg];parbreak()}
      if filled(guide){[Supervisor(s): #guide#if filled(co){[ and #co]}];parbreak()}
      if filled(dept){[Department/Centre: #dept];parbreak()}
      if filled(school){[School: #school];parbreak()}
      [Among the 17 goals (#link("https://sdgs.un.org/goals")[Sustainable Development Goals]), identify the goal addressed in the thesis:]
      parbreak()
      if filled(val("sdg")){val("sdg");parbreak()}
      v(9mm)
      [How the work incorporated in the thesis addressed the above SDG (in 250 words):]
      parbreak()
      if filled(slot("sdg_summary")){slot("sdg_summary")}
    },outlined:false)
  }
  set text(size:12pt,top-edge:12pt,lang:native,dir:if right-to-left{rtl}else{ltr})
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  let words=(
    en:([Acknowledgement],[Abstract],[Table of Contents],[List of Tables],[List of Figures],[Abbreviations],[References],[Chapter],[Appendix],[Keywords]),
    hi:([आभार],[सारांश],[विषय-सूची],[तालिकाओं की सूची],[चित्रों की सूची],[संक्षिप्त रूप],[संदर्भ],[अध्याय],[परिशिष्ट],[मुख्य शब्द]),
    te:([కృతజ్ఞతలు],[సారాంశం],[విషయ సూచిక],[పట్టికల జాబితా],[చిత్రాల జాబితా],[సంక్షిప్త రూపాలు],[సూచనలు],[అధ్యాయం],[అనుబంధం],[ముఖ్య పదాలు]),
    ur:([اظہارِ تشکر],[خلاصہ],[فہرستِ مضامین],[جدولوں کی فہرست],[تصاویر کی فہرست],[اختصارات],[حوالہ جات],[باب],[ضمیمہ],[کلیدی الفاظ])
  ).at(native,default:([Acknowledgement],[Abstract],[Table of Contents],[List of Tables],[List of Figures],[Abbreviations],[References],[Chapter],[Appendix],[Keywords]))
  if named and filled(slot("acknowledgements")){
    front(words.at(0),slot("acknowledgements"),first:not filled(candidate))
  }
  if filled(slot("abstract")){
    front(words.at(1),{
      slot("abstract")
      if filled(meta.keywords){parbreak();[#strong(words.at(9)): #meta.keywords]}
    },first:not(filled(candidate) or (named and filled(slot("acknowledgements")))))
  }
  if have{
    front(words.at(2),{
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,target:heading.where(outlined:true),depth:4)
    },outlined:false,first:not(filled(candidate) or filled(slot("acknowledgements")) or filled(slot("abstract"))))
    context{
      if query(figure.where(kind:table)).len()>0{front(words.at(3),outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{front(words.at(4),outline(title:none,target:figure.where(kind:image)))}
    }
    if filled(slot("abbreviations")){front(words.at(5),slot("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none})
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let chapter(it,appendix:false)={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    centered([#if appendix{words.at(8)}else{words.at(7)} #counter(heading).display(if appendix{"A"}else{"1"})],size:12pt,bold:true)
    if native=="en"{block(width:100%,stroke:(bottom:.5pt),outset:(bottom:3.5pt),centered(it.body,size:12pt,bold:true))}else{centered(it.body,size:12pt,bold:true)}
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    set par(spacing:29.4pt)
    show heading:set block(above:19.05pt,below:8.7pt,sticky:true)
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("bibliography")){
    front(words.at(6),{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      render-bib(slot("bibliography"),hanging-indent:18pt)
    })
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1.1",supplement:words.at(8))
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>chapter(it,appendix:true)
    slot("appendix")
  }
}
