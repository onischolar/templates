#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let vfield(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let title=meta.title
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let d=vfield("degree",d:"phd")
  let degree=(phd:"Doctor of Philosophy",mtech:"Master of Technology",mres:"Master of Technology (by Research)",msc:"Master of Science",btech:"Bachelor of Technology").at(d,default:"Doctor of Philosophy")
  let sans=vfield("font_family",d:"serif")=="sans"
  let body-size=if sans{11pt}else{12pt}
  let lead=body-size*.725
  let face=if sans{latin-sans}else{latin-serif}
  let chapter-size=if sans{22pt}else{24pt}
  let level-two=if sans{16pt}else{17pt}
  let level-three=if sans{13pt}else{14pt}
  let dept=vfield("department")
  let subject=vfield("subject")
  let roll=if named{vfield("roll")}else{""}
  let guide=if named{vfield("supervisor")}else{""}
  let co=if named{vfield("co_supervisor")}else{""}
  let date=vfield("date")
  let full=filled(s("body")) or filled(s("abstract")) or filled(s("appendix")) or filled(s("bibliography"))
  let have=full or filled(candidate)
  let committee=if d=="phd"{[DSC]}else if d=="mres"{[MSC]}else{[Examination Committee]}
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Dissertation]},author:if filled(candidate){(candidate,)}else{()})
  set text(font:face,lang:"en",size:body-size,top-edge:body-size,bottom-edge:0pt,hyphenate:false)
  set page(paper:"a4",margin:(left:31mm,right:25mm,top:25mm,bottom:25mm),numbering:none,header:none,footer:none,footer-descent:16.4pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let line-text(b,size:body-size,bold:false,italic:false)=text(size:size,top-edge:size,weight:if bold{"bold"}else{"regular"},style:if italic{"italic"}else{"normal"},b)
  let centered(b,size:body-size,bold:false,italic:false)=align(center,line-text(b,size:size,bold:bold,italic:italic))
  let emblem()=if filled(s("emblem")){
    show figure:it=>it.body
    block(width:25mm,s("emblem"))
  }
  let identity(centered:false)={
    if centered{
      if filled(dept){align(center,line-text(dept,size:level-three))}
      align(center,line-text([National Institute of Technology Rourkela],size:level-two,bold:true))
    }else{
      grid(columns:(if filled(s("emblem")){25mm}else{0pt},1fr),column-gutter:if filled(s("emblem")){2mm}else{0pt},align:left+bottom,emblem(),{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
        if filled(dept){line-text(dept,size:level-three);linebreak()}
        line-text([National Institute of Technology Rourkela],size:level-two,bold:true)
      })
    }
  }
  v(15mm)
  line-text(title,size:chapter-size,bold:true)
  v(1fr)
  if filled(candidate){line-text(candidate,size:level-two,bold:true)}
  v(2fr)
  identity()
  if have{pagebreak(weak:true)}
  set page(numbering:if have{"i"}else{none},footer:none)
  if have{
    counter(page).update(1)
    v(15mm)
    centered(title,size:chapter-size,bold:true)
    v(1fr)
    centered([Dissertation submitted in partial fulfillment],italic:true)
    centered([of the requirements for the degree of],italic:true)
    centered(degree,size:level-three,bold:true,italic:true)
    if filled(subject){centered([in],italic:true);centered(subject,size:level-three,bold:true,italic:true)}
    v(4mm)
    if filled(candidate){centered([by],italic:true);centered(candidate,size:level-two,bold:true,italic:true)}
    if filled(roll){centered([(Roll Number: #roll)],size:body-size - 2pt)}
    if filled(guide){
      v(5mm)
      centered([based on research carried out],italic:true)
      centered([under the supervision of],italic:true)
      centered(guide,bold:true,italic:true)
      if filled(co){centered([and],italic:true);centered(co,bold:true,italic:true)}
    }
    v(1fr)
    if filled(s("emblem")){align(center,emblem())}
    if filled(date){centered(date)}
    v(3mm)
    identity(centered:true)
    pagebreak(weak:true)
  }
  set par(first-line-indent:0pt,leading:lead,spacing:body-size,justify:true)
  set heading(numbering:none)
  show heading:set text(size:body-size,weight:"bold",top-edge:body-size)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  let section(b,content,listed:true,deep:true,size:chapter-size)={
    pagebreak(weak:true)
    if deep{v(21mm)}
    {
      show heading.where(level:1):set align(center)
      show heading.where(level:1):set text(size:size,top-edge:size,weight:"bold")
      show heading.where(level:1):set block(above:lead,below:21pt,sticky:true)
      heading(numbering:none,outlined:listed,b)
      parbreak()
      content
    }
  }
  let signature(role,n,d:"")=align(center,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    line(length:100%,stroke:.4pt)
    linebreak()
    if filled(n){n;linebreak()}
    text(size:body-size - 1pt,role)
    if filled(d){linebreak();text(size:body-size - 1pt,d)}
  })
  let letterhead()={
    identity()
    line(length:100%,stroke:1pt)
  }
  if filled(candidate){
    letterhead()
    if filled(vfield("sign_date")){align(right,vfield("sign_date"))}
    v(8mm)
    {
      show heading.where(level:1):set text(size:level-two,top-edge:level-two)
      show heading.where(level:1):set align(center)
      heading(numbering:none,[Certificate of Examination])
    }
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      if filled(roll){[Roll Number: #emph(roll)];linebreak()}
      [Name: #emph(candidate)]
      if filled(title){linebreak();[Title of Dissertation: #emph(title)]}
    }
    v(4mm)
    if filled(s("exam_certificate")){s("exam_certificate")}else{
      [We the below signed, after checking the dissertation mentioned above and the official record book(s) of the student, hereby state our approval of the dissertation submitted in partial fulfillment of the requirements of the degree of #emph(degree)#if filled(subject){[ in #emph(subject)]} at National Institute of Technology Rourkela. We are satisfied with the volume, quality, correctness, and originality of the work.]
    }
    v(1fr)
    grid(columns:(1fr,1fr),column-gutter:20mm,row-gutter:14mm,align:left+top,
      if filled(co){signature([Co-Supervisor],co)}else{[]},signature([Principal Supervisor],guide),
      signature([Member, #committee],vfield("member1")),signature([Member, #committee],vfield("member2")),
      signature([Member, #committee],vfield("member3")),signature([External Examiner],vfield("examiner")),
      signature([Chairperson, #committee],vfield("chair")),signature([Head of the Department],vfield("head")))
    v(15mm)
    pagebreak(weak:true)
    letterhead()
    v(5mm)
    {
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      if filled(guide){strong(guide);linebreak();vfield("supervisor_details")}
      if filled(co){parbreak();strong(co);linebreak();vfield("co_details")}
    }
    if filled(vfield("sign_date")){v(12mm);align(right,vfield("sign_date"))}
    v(12mm)
    {
      show heading.where(level:1):set text(size:level-two,top-edge:level-two)
      show heading.where(level:1):set align(center)
      heading(numbering:none,if filled(co){[Supervisors’ Certificate]}else{[Supervisor’s Certificate]})
    }
    v(10mm)
    if filled(s("certificate")){s("certificate")}else{
      [This is to certify that the work presented in the dissertation#if filled(title){[ entitled #emph(title)]} submitted by #emph(candidate)#if filled(roll){[, Roll Number #emph(roll)]}, is a record of original research carried out under my/our supervision and guidance in partial fulfillment of the requirements of the degree of #emph(degree)#if filled(subject){[ in #emph(subject)]}. Neither this dissertation nor any part of it has been submitted earlier for any degree or diploma to any institute or university in India or abroad.]
    }
    v(15mm)
    if filled(co){
      grid(columns:(1fr,1fr),column-gutter:20mm,align:left+top,signature(vfield("co_details"),co),signature(vfield("supervisor_details"),guide))
    }else{align(right,block(width:50%,signature(vfield("supervisor_details"),guide)))}
  }
  if named and filled(s("dedication")){section([Dedication],s("dedication"))}
  if filled(candidate){
    section([Declaration of Originality],{
      if filled(s("declaration")){s("declaration")}else{
        [I, #emph(candidate)#if filled(roll){[, Roll Number #emph(roll)]}, hereby declare that this dissertation#if filled(title){[ entitled #emph(title)]} presents my original work carried out as a student of NIT Rourkela and, to the best of my knowledge, contains no material previously published or written by another person, nor any material presented by me for the award of any degree or diploma of NIT Rourkela or any other institution. Any contribution made to this research by others, with whom I have worked at NIT Rourkela or elsewhere, is explicitly acknowledged in the dissertation. Works of other authors cited in this dissertation have been duly acknowledged under the sections “Reference” or “Bibliography”. I have also submitted my original research records to the scrutiny committee for evaluation of my dissertation.]
        parbreak()
        [I am fully aware that in case of any non-compliance detected in future, the Senate of NIT Rourkela may withdraw the degree awarded to me on the basis of the present dissertation.]
      }
      v(12mm)
      grid(columns:(1fr,1fr),align:(left+top,right+top),{
        set par(first-line-indent:0pt,justify:false)
        if filled(vfield("sign_date")){vfield("sign_date");linebreak()}
        [NIT Rourkela]
      },emph(candidate))
    })
  }
  if named and filled(s("acknowledgements")){
    section([Acknowledgment],{
      s("acknowledgements")
      v(12mm)
      grid(columns:(1fr,1fr),align:(left+top,right+top),[ #vfield("sign_date") #linebreak() NIT Rourkela ],[ #emph(candidate) #if filled(roll){linebreak();[Roll Number: #roll]} ])
    })
  }
  if filled(s("abstract")){
    section([Abstract],{
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();strong(emph([Keywords: #meta.keywords_list.join("; ")]))}
    })
  }
  let folio(fmt)=context align(center,move(dx:-3mm,counter(page).display(fmt)))
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"))
    section([Contents],{
      set par(first-line-indent:0pt,leading:0pt,spacing:lead,justify:false)
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry.where(level:1):it=>block(width:100%,above:body-size*1.2,below:0pt,link(it.element.location(),{
        if it.element.numbering!=none{it.prefix();h(.6em)}
        it.body()
        h(1fr)
        it.page()
      }))
      outline(title:none,depth:3,target:heading.where(outlined:true))
    },listed:false)
    context{
      if query(figure.where(kind:image)).len()>0{section([List of Figures],{set par(leading:0pt,spacing:0pt);outline(title:none,target:figure.where(kind:image))})}
      if query(figure.where(kind:table)).len()>0{section([List of Tables],{set par(leading:0pt,spacing:0pt);outline(title:none,target:figure.where(kind:table))})}
    }
    if filled(s("algorithms")){section([List of Algorithms],s("algorithms"))}
    if filled(s("abbreviations")){section([List of Abbreviations],s("abbreviations"))}
    if filled(s("symbols")){section([List of Symbols],s("symbols"))}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  let running-head=context{
    let pg=here().page()
    let chapters=query(heading.where(level:1)).filter(h=>h.numbering!=none and h.location().page() <= pg)
    if chapters.len()>0 and chapters.last().location().page() < pg{
      let last=chapters.last()
      let any-title=query(heading.where(level:1)).any(h=>h.location().page()==pg)
      if not any-title{
        set text(size:body-size,style:"italic")
        let n=counter(heading).at(last.location()).first()
        let prefix=if last.numbering=="A.1.1"{[Appendix #numbering("A",n)]}else{[Chapter #n]}
        [#strong(prefix) #h(1fr) #last.body]
        line(length:100%,stroke:.4pt)
      }
    }
  }
  set page(numbering:if full{"1"}else{none},footer:if full{folio("1")}else{none},header:if full{running-head}else{none},header-ascent:10pt)
  set par(first-line-indent:1em,leading:lead,spacing:body-size,justify:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:7pt)
  show figure.caption:set text(size:body-size - 1pt,top-edge:body-size - 1pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  set table(align:left+top,inset:(left:4pt,right:4pt,top:3pt,bottom:7pt))
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:body-size - 2pt,top-edge:body-size - 2pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  let start()={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    v(22mm)
  }
  if filled(s("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1")
    show heading.where(level:1):it=>{
      start()
      align(left,line-text([Chapter #counter(heading).display("1")],size:level-two,bold:true))
      centered(it.body,size:chapter-size,bold:true)
      v(21pt)
    }
    show heading.where(level:2):set text(size:level-two,top-edge:level-two)
    show heading.where(level:3):set text(size:level-three,top-edge:level-three)
    show heading.where(level:4):set heading(numbering:none)
    s("body")
  }
  if filled(s("bibliography")){
    section([References],{
      set text(size:body-size - 1pt,top-edge:body-size - 1pt)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
      render-bib(s("bibliography"),hanging-indent:18pt,entry-spacing:10pt)
    })
  }
  if filled(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>{
      start()
      align(left,line-text([Appendix #counter(heading).display("A")],size:level-two,bold:true))
      centered(it.body,size:chapter-size,bold:true)
      v(21pt)
    }
    show heading.where(level:4):set heading(numbering:none)
    set par(leading:0pt,spacing:body-size)
    s("appendix")
  }
  if filled(s("consulted")){section([Bibliography],s("consulted"))}
  if named and filled(s("publications")){section([Dissemination],s("publications"))}
  if named and filled(s("vita")){section([Vita],s("vita"))}
  if filled(s("index")){section([Index],s("index"))}
}
