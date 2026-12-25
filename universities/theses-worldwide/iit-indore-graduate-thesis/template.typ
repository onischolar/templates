#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  let val(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let filled(x) = x not in (none,"",[],[ ])
  let title = meta.title
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len()>0 {meta.authors.first().name} else {""}
  let degree = val("degree",default:"phd")
  let phd=degree=="phd"
  let ms=degree=="msr"
  let degree-name=if phd{"Doctor of Philosophy"}else if ms{"Master of Science (Research)"}else{"Master of Science"}
  let short=if phd{"Ph.D."}else if ms{"MS (Research)"}else{"M.Sc."}
  let dept=val("department")
  let selected-kind=val("department_kind",default:"auto")
  let dept-kind=if selected-kind=="auto"{if degree=="msc"{"department"}else{"discipline"}}else{selected-kind}
  let unit=if filled(dept){upper(if dept-kind=="school" {if dept.starts-with("School"){dept}else{"School of "+dept}}else if dept-kind=="department"{"Department of "+dept}else{"Discipline of "+dept})}else{""}
  let submitted=val("date")
  let guides=if named{(val("supervisor"),val("co_supervisor")).filter(filled)}else{()}
  let have=filled(slot("body")) or filled(slot("abstract")) or filled(slot("appendix")) or filled(slot("bibliography"))
  let front=have or filled(candidate)
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:14mm,right:14mm,top:25.4mm,bottom:25.4mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  let centered(b,size:12pt,bold:false)=align(center,text(size:size,top-edge:size,weight:if bold{"bold"}else{"regular"},b))
  let emblem(w)=if filled(slot("emblem")){
    show figure:it=>it.body
    block(width:w,slot("emblem"))
  }
  let cover(inner:false)={
    centered(upper(title),size:if inner and ms {22pt}else{24pt},bold:true)
    v(if inner{16mm}else{10mm})
    if inner{
      centered([A THESIS],size:16pt,bold:true)
      v(6mm)
      centered(emph[Submitted in #if ms{[fulfillment]}else{[partial fulfillment]} of the],size:16pt)
      centered(emph[requirements for the award of the degree],size:16pt)
      centered(emph[of],size:16pt)
      centered(if phd{upper(degree-name)}else{degree-name},size:16pt,bold:true)
    }else{
      centered([#short Thesis],size:20pt,bold:true)
    }
    v(if inner{10mm}else{1fr})
    if filled(candidate){
      centered(if inner{emph[by]}else{[By]},size:if inner{14pt}else{20pt})
      centered(upper(candidate),size:18pt,bold:true)
    }
    v(1fr)
    if filled(slot("emblem")){
      align(center,emblem(40mm))
      v(1fr)
    }
    if filled(unit){centered(unit,size:18pt,bold:true)}
    centered([INDIAN INSTITUTE OF TECHNOLOGY INDORE],size:22pt,bold:true)
    if filled(submitted){centered(upper(submitted),size:14pt,bold:true)}
    v(16mm)
  }
  cover()
  if front{
    pagebreak(weak:true)
    cover(inner:true)
    if filled(candidate){
      pagebreak(weak:true)
      {
        set par(leading:8.7pt,spacing:8.7pt,justify:true,first-line-indent:14pt)
        grid(columns:(if filled(slot("emblem")){24mm}else{0pt},1fr),column-gutter:3mm,align:center+horizon,
          emblem(22mm),centered([INDIAN INSTITUTE OF TECHNOLOGY INDORE],size:18pt,bold:true))
        if not phd{v(5mm);centered([CANDIDATE’S DECLARATION],size:16pt,bold:true)}
        v(7mm)
        if filled(slot("declaration")){slot("declaration")}else{
          [I hereby certify that the work which is being presented in #if filled(title){[the thesis entitled #strong(upper(title))]}else{[this thesis]} in the #if ms{[fulfillment]}else{[partial fulfillment]} of the requirements for the award of the degree of #strong(upper(degree-name))#if filled(unit){[ and submitted in the #strong(unit)]}, Indian Institute of Technology Indore, is an authentic record of my own work#if filled(val("start_date")) and filled(submitted){[ carried out during the time period from #val("start_date") to #submitted]}#if guides.len()>0{[ under the supervision of #guides.join(" and ")]}.]
          parbreak()
          [The matter presented in this thesis has not been submitted by me for the award of any other degree of this or any other institute.]
        }
        let signature(role,name:"")=align(right,{
          set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
          v(10mm)
          line(length:48mm,stroke:.5pt)
          linebreak()
          text(size:10pt,role)
          if filled(name){linebreak();strong(name)}
        })
        signature([Signature of the student with date],name:upper(candidate))
        line(length:100%,stroke:(paint:black,thickness:.5pt,dash:"dashed"))
        [This is to certify that the above statement made by the candidate is correct to the best of my/our knowledge.]
        if guides.len()>1{
          grid(columns:(1fr,1fr),column-gutter:5mm,
            signature([Signature of Thesis Supervisor #1],name:guides.at(0)),
            signature([Signature of Thesis Supervisor #2],name:guides.at(1)))
        }else{
          signature([Signature of Thesis Supervisor with date],name:guides.at(0,default:""))
        }
        line(length:100%,stroke:(paint:black,thickness:.5pt,dash:"dashed"))
        if filled(val("oral_date")){
          [#strong(candidate) has successfully given the #short Oral Examination held on #val("oral_date").]
        }else{
          [#short Oral Examination]
        }
        if phd{
          if guides.len()>1{
            grid(columns:(1fr,1fr),column-gutter:5mm,
              signature([Signature of Thesis Supervisor #1],name:guides.at(0)),
              signature([Signature of Thesis Supervisor #2],name:guides.at(1)))
          }else{signature([Signature of Thesis Supervisor with date],name:guides.at(0,default:""))}
        }else if ms{
          grid(columns:(1fr,1fr),column-gutter:5mm,
            signature([Signature of Chairperson (OEB) with date]),
            signature([Signature(s) of Thesis Supervisor(s) with date],name:guides.join(" / ")),
            signature([Signature of Convener, DPGC with date]),
            signature([Signature of Head of Discipline with date]))
        }else{
          grid(columns:(1fr,1fr),column-gutter:5mm,
            signature([Signature(s) of Supervisor(s) of MSc thesis],name:guides.join(" / ")),
            signature([Convener, DPGC]),
            signature([Signature of PSPC Member 1]),
            signature([Signature of PSPC Member 2]))
        }
        line(length:100%,stroke:(paint:black,thickness:.5pt,dash:"dashed"))
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  let folio(fmt)=context align(center,counter(page).display(fmt))
  // The written school rule specifies two-sided printing and binding margins.
  set page(margin:(inside:2.5in,outside:1in,top:1in,bottom:1in),numbering:if front{"i"}else{none},footer:if front{folio("i")}else{none},footer-descent:8pt)
  set par(first-line-indent:1em,leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  let section(title,b,listed:false)={
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center)
      show heading.where(level:1):set text(size:16pt,top-edge:16pt)
      heading(numbering:none,outlined:listed,title)
      parbreak()
      b
    }
  }
  if named and filled(slot("acknowledgements")){section([ACKNOWLEDGEMENTS],slot("acknowledgements"))}
  if named and filled(slot("dedication")){section([DEDICATION],slot("dedication"))}
  if filled(slot("abstract")){
    section(if phd{[SYNOPSIS]}else{[Abstract]},{
      slot("abstract")
      if filled(meta.keywords){parbreak();[ #strong[Keywords:] #meta.keywords ]}
    })
  }
  if named and filled(slot("publications")){section([LIST OF PUBLICATIONS],slot("publications"))}
  if have{
    section([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,target:heading.where(outlined:true),depth:4)
    })
    context{
      if query(figure.where(kind:image)).len()>0{section([LIST OF FIGURES],outline(title:none,target:figure.where(kind:image)),listed:true)}
      if query(figure.where(kind:table)).len()>0{section([LIST OF TABLES],outline(title:none,target:figure.where(kind:table)),listed:true)}
    }
    if filled(slot("nomenclature")){section([NOMENCLATURE],slot("nomenclature"),listed:true)}
    if filled(slot("acronyms")){section([ACRONYMS],slot("acronyms"),listed:true)}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none})
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let chapter-number(..nums)={
    let n=nums.pos()
    if n.len()==1{[Chapter #n.first():]}else{numbering("1.1.1.1",..n)}
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:chapter-number)
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      reset()
      align(left,text(size:16pt,top-edge:16pt,weight:"bold",[Chapter #counter(heading).get().first()]))
      v(4.3pt)
      centered(it.body,size:18pt,bold:true)
    }
    slot("body")
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..nums)=>{
      let n=nums.pos()
      if n.len()==1{[APPENDIX-#numbering("A",n.first())]}else{numbering("A.1.1.1",..n)}
    },supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      reset()
      centered([APPENDIX-#counter(heading).display("A")],size:16pt,bold:true)
      centered(it.body,size:16pt,bold:true)
    }
    slot("appendix")
  }
  if filled(slot("bibliography")){
    section([REFERENCES],{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      render-bib(slot("bibliography"),hanging-indent:18pt)
    },listed:true)
  }
}
