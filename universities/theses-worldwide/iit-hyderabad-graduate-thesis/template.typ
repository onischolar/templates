#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let value(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let filled(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd = value("degree",default:"phd") == "phd"
  let degree = if phd {[Doctor of Philosophy]}else{[Master of Technology]}
  let university = [Indian Institute of Technology Hyderabad]
  let title = meta.title
  let size = if value("body_size",default:"12")=="11"{11pt}else{12pt}
  let interval = size*1.5
  let leading = interval - size
  let paper = value("paper",default:"a4")
  let letter = paper == "us-letter"
  set document(title:if filled(title){title}else{[Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:paper,margin:if letter{(left:1.5in,right:1.25in,top:1in,bottom:1in)}else{(left:1.25in,right:1in,top:1in,bottom:1.25in)},numbering:none,footer:none,header:none,footer-descent:20pt)
  set text(font:latin-serif,size:size,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:18pt,leading:leading,spacing:leading,justify:true)
  let centered(body,size:size,bold:false) = align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  let emblem(width) = {
    if value("emblem",default:"yes")=="yes" and filled(slot("emblem")) {
      show figure:it=>it.body
      align(center,block(width:width,slot("emblem")))
    }
  }
  {
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
    v(8mm)
    centered(title,size:21pt,bold:true)
    v(1fr)
    if filled(candidate){centered(candidate)}
    v(1fr)
    centered([A Thesis Submitted to])
    centered(university)
    centered([In Partial Fulfillment of the Requirements for])
    centered([The Degree of #degree])
    v(1fr)
    emblem(57mm)
    v(1fr)
    if filled(value("department")){centered(value("department"))}
    v(1fr)
    if filled(value("date")){centered(value("date"))}
    v(1fr)
    if named and filled(candidate) {
      if filled(slot("copyright")){slot("copyright")}else{
        centered([© #if filled(value("year")){[ #value("year")]} by #candidate],bold:true)
        centered([All rights reserved],bold:true)
      }
    }
    v(13mm)
  }
  set heading(numbering:none)
  show heading:set text(size:17pt,weight:"bold",top-edge:size)
  show heading:set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading)
  show heading:set block(above:leading,below:leading,sticky:true)
  show heading.where(level:1):set align(center)
  let front(label,body,outlined:false,large:false) = {
    pagebreak(weak:true)
    if large{v(25mm)}
    {
      show heading.where(level:1):set text(size:if large{25pt}else{17pt},weight:"bold")
      show heading.where(level:1):set align(if large{left}else{center})
      heading(numbering:none,outlined:outlined,label)
    }
    body
  }
  let role(person,label) = {
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(right,block(width:90mm,align(right,[
      #line(length:35mm,stroke:.5pt)
      #linebreak()
      #if filled(person){person;linebreak()}
      #label
    ])))
  }
  if named and filled(candidate) {
    front([Declaration],{
      if filled(slot("declaration")){slot("declaration")}else{
        [I declare that this thesis is my own work. Where ideas, words or materials of others have been used, the original sources have been appropriately cited. I have adhered to the principles of academic honesty and integrity, and have not misrepresented, fabricated or falsified any data, facts, sources or ideas in this submission. I understand that violations of academic integrity may lead to disciplinary action by the Institute.]
      }
      v(18mm)
      {
        set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:3pt)
        align(right,block(width:50mm,align(right,[
          #line(length:35mm,stroke:.5pt)
          #linebreak()
          (Signature)
          #v(8mm)
          #strong(candidate)
          #linebreak()
          #line(length:35mm,stroke:.5pt)
          #linebreak()
          (Name)
          #v(7mm)
          #strong(value("roll"))
          #linebreak()
          #line(length:35mm,stroke:.5pt)
          #linebreak()
          (Roll No.)
        ])))
      }
    })
    front([Approval Sheet],{
      if filled(slot("approval")){slot("approval")}else{
        [This thesis #if filled(title){[entitled #strong(title)]} by #candidate is approved for the degree of #degree from IIT Hyderabad.]
        v(8mm)
        if phd {
          role(value("examiner_external"),[External Examiner])
          v(7mm)
          if filled(value("examiner_second")){
            role(value("examiner_second"),[Examiner 2])
            v(7mm)
          }
          role(value("examiner_internal"),[Internal Examiner])
          v(7mm)
          role(value("adviser"),[Adviser])
          if filled(value("co_adviser")) {
            v(7mm)
            role(value("co_adviser"),[Co-Adviser])
          }
          v(7mm)
          role(value("chair"),[Chairman])
        }else{
          role(value("adviser"),[Adviser])
          if filled(value("co_adviser")){
            v(7mm)
            role(value("co_adviser"),[Co-Adviser])
          }
          v(7mm)
          role(value("examiner_external"),[External Examiner])
          v(7mm)
          role(value("examiner_internal"),[Internal Examiner])
        }
      }
    })
  }
  let roman-footer = context align(center,move(dx:-.125in,counter(page).display("i")))
  if filled(slot("abstract")) or filled(slot("body")) or (named and (filled(slot("acknowledgements")) or filled(slot("dedication")))) {
    pagebreak(weak:true)
    set page(numbering:"i",footer:roman-footer)
    if named and filled(slot("acknowledgements")){front([Acknowledgements],slot("acknowledgements"))}
    if named and filled(slot("dedication")){pagebreak(weak:true);align(center+horizon,emph(slot("dedication")))}
    if filled(slot("abstract")){front([Abstract],{slot("abstract");if filled(meta.keywords){parbreak();[*Keywords:* #meta.keywords]}})}
    context {
      if query(heading.where(outlined:true)).len()>0 {
        front([Contents],{set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading);outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em)},large:true)
      }
      if query(figure.where(kind:table)).len()>0{
        front([List of Tables],{set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading);outline(title:none,target:figure.where(kind:table))},outlined:true,large:true)
      }
      if query(figure.where(kind:image)).len()>0{
        front([List of Figures],{set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading);outline(title:none,target:figure.where(kind:image))},outlined:true,large:true)
      }
    }
    if filled(slot("algorithms")){front([List of Algorithms],slot("algorithms"),outlined:true,large:true)}
    if filled(slot("listings")){front([List of Listings],slot("listings"),outlined:true,large:true)}
    if filled(slot("symbols")) or filled(slot("abbreviations")) {
      front([Nomenclature],{
        if filled(slot("symbols")){slot("symbols")}
        if filled(slot("abbreviations")){parbreak();slot("abbreviations")}
      },outlined:true,large:true)
    }
  }
  if filled(slot("body")) or filled(slot("appendix")) or filled(slot("bibliography")){
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:"1",footer:context align(center,move(dx:-.125in,counter(page).display("1"))))
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:8pt)
  show figure:set block(above:leading,below:leading)
  show figure.where(kind:table):set figure.caption(position:if value("table_caption",default:"below")=="above"{top}else{bottom})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show heading.where(level:2):set text(size:17pt)
  show heading.where(level:3):set text(size:14pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  let chapter(it,appendix:false) = {
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set align(left)
    v(31mm)
    set text(size:25pt,weight:"bold",top-edge:size)
    block(above:0pt,below:0pt,[#if appendix{[Appendix]}else{[Chapter]} #counter(heading).display(if appendix{"A"}else{"1"})])
    v(16mm)
    block(above:0pt,below:leading,sticky:true,it.body)
    v(14mm)
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it,appendix:true)
    slot("appendix")
  }
  if filled(slot("bibliography")){
    front([References],{
      set par(first-line-indent:0pt,leading:leading,spacing:leading)
      render-bib(slot("bibliography"))
    },outlined:true,large:true)
  }
  if named and filled(slot("publications")){front([Publications],slot("publications"),outlined:true,large:true)}
}
