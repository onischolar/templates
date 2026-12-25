#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let title=meta.title
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let d=get("degree",d:"mphil")
  let phd=d=="phd"
  let degree=(bs:"Bachelor of Science",ms:"Master of Science",mphil:"Master of Philosophy",phd:"Doctor of Philosophy").at(d,default:"Master of Philosophy")
  let subject=get("subject")
  let dept=get("department")
  let roll=if named{get("roll")}else{""}
  let guide=if named{get("supervisor")}else{""}
  let co=if named{get("co_supervisor")}else{""}
  let year=get("year")
  let full=filled(s("body")) or filled(s("abstract")) or filled(s("bibliography")) or filled(s("appendix"))
  let have=full or filled(candidate)
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(right,[(Continued)]);v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{[Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:none,footer:none,numbering:none,footer-descent:34pt)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  let centered(b,size:12pt,bold:false,italic:false)=align(center,text(size:size,top-edge:size,weight:if bold{"bold"}else{"regular"},style:if italic{"italic"}else{"normal"},b))
  let emblem(w)=if filled(s("emblem")){
    show figure:it=>it.body
    align(center,block(width:w,s("emblem")))
  }else{v(if w==70mm{70mm}else{55mm})}
  let institutional()={
    if filled(dept){centered(dept,size:14pt,bold:true)}
    centered([Faculty of Natural Sciences],size:14pt,bold:true)
    centered([Quaid-i-Azam University, Islamabad],size:14pt,bold:true)
    if filled(year){centered(str(year),size:14pt,bold:true)}
  }
  v(6mm)
  centered(upper(title),size:14pt,bold:true)
  v(6mm)
  emblem(70mm)
  v(1fr)
  if filled(candidate){
    centered([By],size:14pt,bold:true)
    centered(candidate,size:14pt,bold:true)
  }
  v(1fr)
  institutional()
  v(25mm)
  let front-head=context{
    align(right,counter(page).display("i"))
    line(length:100%,stroke:.4pt)
  }
  if have{
    counter(page).update(0)
    pagebreak(weak:true)
  }
  set page(numbering:if have{"i"}else{none},header:if have{front-head}else{none},footer:none,header-ascent:7pt)
  if have{
    if get("invocation",d:true){
      v(46mm)
      if filled(s("invocation_art")){
        show figure:it=>it.body
        align(center,block(width:90mm,s("invocation_art")))
      }else{
        centered(text(lang:"ar",dir:rtl,[بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ]),size:25pt)
      }
      v(15mm)
      centered(emph[In the Name of Allah The Most Merciful and The Most Beneficent],size:14pt)
      pagebreak(weak:true)
    }
    v(6mm)
    centered(upper(title),size:14pt,bold:true)
    v(5mm)
    emblem(55mm)
    v(1fr)
    if filled(candidate){centered([By],size:14pt,bold:true);centered(candidate,size:14pt,bold:true)}
    v(5mm)
    centered(emph([A THESIS SUBMITTED IN THE PARTIAL FULFILLMENT OF THE REQUIREMENTS FOR THE DEGREE OF #upper(degree)#if filled(subject){[ IN #upper(subject)]}]),size:11pt)
    if filled(guide){v(3mm);centered([Supervised By],size:14pt,bold:true);centered(guide,size:14pt,bold:true)}
    if filled(co){centered(co,size:14pt,bold:true)}
    v(1fr)
    institutional()
    v(20mm)
  }
  set par(first-line-indent:12pt,leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  let section(b,content,listed:false,center-title:true,deep:false,after:12pt,extra-top:0pt)={
    pagebreak(weak:true)
    if deep{v(32mm)}
    if extra-top>0pt{v(extra-top)}
    {
      show heading.where(level:1):set align(if center-title{center}else{left})
      show heading.where(level:1):set text(size:24pt,top-edge:24pt,weight:"bold")
      show heading.where(level:1):set block(above:6pt,below:after,sticky:true)
      heading(numbering:none,outlined:listed,b)
      parbreak()
      content
    }
  }
  let sign-row()={
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    grid(columns:(1fr,1fr),align:left+top,column-gutter:12mm,[Dated: #get("sign_date")],{
      [Signature:]
      linebreak()
      line(length:45mm,stroke:.4pt)
      if filled(candidate){linebreak();candidate}
    })
  }
  if filled(candidate){
    section(if phd{[Author’s Declaration]}else{[Declaration]},{
      set par(leading:12pt,spacing:12pt)
      if filled(s("declaration")){s("declaration")}else if phd{
        [I, #candidate, hereby state that my PhD thesis#if filled(title){[ titled #strong(title)]} is my own work and has not been submitted previously by me for taking any degree from Quaid-i-Azam University, Islamabad. At any time if my statement is found to be incorrect even after my graduation the University has the right to withdraw my PhD degree.]
      }else{
        [I #candidate hereby solemnly declare that this thesis#if filled(title){[ titled #emph(title)]}.]
        list([This work was done wholly in candidature for the degree of #degree#if filled(subject){[ in #subject]} at this University.],[Where I got help from the published work of others, this is always clearly stated.],[Where I have quoted from the work of others, the source is always mentioned. Except of such quotations, this thesis is entirely my own research work.],[Where the thesis is based on work done by myself jointly with my supervisor, I have made clear what was done by others and what I have suggested.],spacing:12pt)
      }
      v(20mm)
      sign-row()
    },deep:true,after:22pt,extra-top:22pt)
    if phd or filled(s("supervisor_declaration")){
      section([Supervisor’s Declaration],{
        if filled(s("supervisor_declaration")){s("supervisor_declaration")}else{
          [I hereby declare that the PhD candidate #candidate#if filled(roll){[ (Reg. No. #roll)]} has completed this thesis#if filled(title){[ titled #strong(title)]} under my supervision. I recommend it for submission in candidacy for the degree of Doctor of Philosophy#if filled(subject){[ in #subject]}.]
        }
        v(20mm)
        align(right,block(width:55%,{
          align(right,line(length:45mm,stroke:.4pt))
          align(right,strong(guide))
          if filled(get("supervisor_details")){align(right,get("supervisor_details"))}
          if filled(dept){align(right,dept)}
          align(right,[Quaid-i-Azam University, Islamabad])
        }))
      },deep:true)
    }
    if phd or filled(s("plagiarism")){
      section([Plagiarism Undertaking],{
        if filled(s("plagiarism")){s("plagiarism")}else{
          [I solemnly declare that research work presented in the thesis#if filled(title){[ titled #strong(title)]} is solely my research work with no significant contribution from any other person. Small contribution/help wherever taken has been duly acknowledged and that complete thesis has been written by me.]
          parbreak()
          [I understand the zero-tolerance policy of the HEC and Quaid-i-Azam University, Islamabad towards plagiarism. Therefore, I as an Author of the above titled thesis declare that no portion of my thesis has been plagiarized and any material used as reference is properly referred/cited.]
          parbreak()
          [I undertake that if I am found guilty of any formal plagiarism in the above titled thesis even after award of PhD degree, the University reserves the right to withdraw/revoke my PhD degree and that HEC and the University has the right to publish my name on the HEC/University Website on which names of students are placed who submitted plagiarized theses.]
        }
        v(20mm)
        sign-row()
      },deep:true)
    }
    if phd or filled(s("certificate")){
      section([Certificate of Approval],{
        if filled(s("certificate")){s("certificate")}else{
          [This is to certify that the research work presented in this thesis#if filled(title){[, entitled #emph(title)]} was conducted by #candidate#if filled(guide){[ under the supervision of #guide]}. No part of this thesis has been submitted anywhere else for any other degree. This thesis is submitted to #if filled(dept){[#dept, ]} Quaid-i-Azam University, Islamabad in partial fulfillment of the requirements for the degree of #degree#if filled(subject){[ in #subject]}.]
          v(4mm)
          let signed(role,n,details:"")=grid(columns:(1.3fr,1fr),column-gutter:8mm,align:left+top,{
            set par(first-line-indent:0pt,justify:false)
            role
            if filled(n){linebreak();strong(n)}
            if filled(details){linebreak();details}
          },{
            set par(first-line-indent:0pt,justify:false)
            [Signature:]
            linebreak()
            line(length:45mm,stroke:.4pt)
          })
          signed([Student Name],candidate)
          v(6mm)
          [Examination Committee:]
          signed([External Examiner],get("examiner1"),details:get("examiner1_details"))
          v(6mm)
          signed([External Examiner],get("examiner2"),details:get("examiner2_details"))
          v(6mm)
          signed([Supervisor],guide)
          if filled(co){v(6mm);signed([Co-Supervisor],co)}
          v(6mm)
          signed([Chairperson],get("head"))
        }
      })
    }
  }
  if named and filled(s("dedication")){section([Dedication],align(center,s("dedication")),deep:true,after:38pt,extra-top:22pt)}
  if named and filled(s("acknowledgements")){section([Acknowledgments],s("acknowledgements"),after:25pt,extra-top:10pt)}
  if filled(s("abstract")){section([Abstract],{s("abstract");if filled(meta.keywords){parbreak();[Keywords: #meta.keywords]}},after:25pt,extra-top:10pt)}
  let folio(fmt)=context align(center,numbering(fmt,here().page()-1))
  if full{
    pagebreak(weak:true)
    set page(numbering:"i",header:none,footer:folio("i"))
    section([Contents],{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry.where(level:1):it=>block(width:100%,above:10pt,link(it.element.location(),{
        if it.element.numbering!=none{it.prefix();h(.5em)}
        it.body()
        h(1fr)
        it.page()
      }))
      outline(title:none,depth:4,target:heading.where(outlined:true))
    },center-title:false,deep:true,after:57pt)
    context{
      if query(figure.where(kind:table)).len()>0{section([List of Tables],outline(title:none,target:figure.where(kind:table)),listed:false,center-title:false,deep:true,after:57pt)}
      if query(figure.where(kind:image)).len()>0{section([List of Figures],outline(title:none,target:figure.where(kind:image)),listed:false,center-title:false,deep:true,after:57pt)}
    }
    if filled(s("abbreviations")){section([List of Abbreviations],s("abbreviations"),listed:false,center-title:false,deep:true,after:57pt)}
    counter(page).update(0)
    pagebreak(weak:true)
  }
  let current()={
    let pg=here().page()
    let h=query(heading.where(level:1)).filter(x=>x.location().page() <= pg)
    if h.len()>0{h.last()}else{none}
  }
  let running=context{
    let current-heading=current()
    if current-heading!=none and current-heading.numbering!=none and current-heading.location().page() < here().page(){
      let n=counter(heading).at(current-heading.location()).first()
      let prefix=if current-heading.numbering=="A.1.1.1"{[Appendix #numbering("A",n)]}else{[Chapter #n.]}
      [#strong(prefix) #strong(current-heading.body) #h(1fr) #counter(page).display("1")]
      line(length:100%,stroke:.4pt)
    }
  }
  let body-folio=context{
    let current-heading=current()
    if current-heading==none or current-heading.numbering==none or current-heading.location().page()==here().page(){align(center,counter(page).display("1"))}
  }
  set page(numbering:if full{"1"}else{none},header:if full{running}else{none},footer:if full{body-folio}else{none})
  set par(first-line-indent:1em,leading:6pt,spacing:6pt,justify:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:7pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:image):c=>block(width:100%,align(left,c))
  set table(align:left+top,inset:(left:4pt,right:4pt,top:3pt,bottom:7pt))
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let start()={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    v(32mm)
  }
  let chapter-head(it,prefix)={
    start()
    align(left,text(size:24pt,top-edge:24pt,weight:"bold",prefix))
    v(27pt)
    align(left,text(size:24pt,top-edge:24pt,weight:"bold",it.body))
    v(40pt)
  }
  if filled(s("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter-head(it,[Chapter #counter(heading).display("1")])
    show heading.where(level:2):set text(size:17pt,top-edge:17pt)
    show heading.where(level:2):set block(above:12pt,below:18pt,sticky:true)
    show heading.where(level:3):set text(size:14pt,top-edge:14pt)
    s("body")
  }
  if filled(s("appendix")){
    pagebreak(weak:true)
    {
      show heading.where(level:1):set align(center+horizon)
      show heading.where(level:1):set text(size:24pt,weight:"bold",top-edge:24pt)
      heading(numbering:none,[Appendices])
    }
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    show heading.where(level:1):it=>chapter-head(it,[Appendix #counter(heading).display("A")])
    s("appendix")
  }
  if filled(s("bibliography")){
    section([References],{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      render-bib(s("bibliography"),hanging-indent:18pt)
    },center-title:false,deep:true,listed:true,after:46pt)
  }
}
