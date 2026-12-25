#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let value(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let filled(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len()>0 {meta.authors.first().name}else{""}
  let guide = if named {value("supervisor")}else{""}
  let joint = if named {value("co_supervisor")}else{""}
  let joint2 = if named {value("co_supervisor2")}else{""}
  let lng = str(meta.at("lang",default:"en")).split("-").first()
  let native = if lng in ("hi","ur"){lng}else{"en"}
  let tr(en,hi,ur) = if native=="hi"{hi}else if native=="ur"{ur}else{en}
  let university = [Jamia Millia Islamia]
  let title = meta.title
  let dupl = value("printing",default:"duplex")=="duplex"
  let green = value("cover_color",default:"white")=="green"
  set document(title:if filled(title){title}else{[Ph.D. Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:if dupl{(inside:1.5in,outside:1in,top:1in,bottom:1in)}else{(left:1.5in,right:1in,top:1in,bottom:1in)},numbering:none,header:none,footer:none,footer-descent:20pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
  let centered(body,size:12pt,bold:false) = align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  let mark(width) = {
    if value("emblem",default:"yes")=="yes" and filled(slot("emblem")){
      show figure:it=>it.body
      align(center,block(width:width,slot("emblem")))
    }
  }
  let supervisors() = {
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    let people = ((guide,[Supervisor]),(joint,[Co-Supervisor]),(joint2,[Co-Supervisor])).filter(x=>filled(x.first()))
    if people.len()>0{
      grid(columns:people.map(_=>1fr),column-gutter:3mm,align:center+top,
        ..people.map(x=>[
          #strong(x.first()) #linebreak()
          #x.last()
        ]))
    }
  }
  {
    set page(margin:(left:26mm,right:26mm,top:25mm,bottom:25mm))
    set text(fill:if green{rgb("#f0f0ec")}else{black})
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    let ink = if green{rgb("#f0f0ec")}else{black}
    block(fill:if green{rgb("#103c2a")}else{none},stroke:1pt+ink,grid(columns:(31mm,1fr),rows:(212mm,),stroke:.7pt+ink,inset:5mm,align:center+top,
      block(height:200mm,[
        #centered([Ph.D. Thesis])
        #v(1fr)
        #if filled(candidate){centered(candidate)}
        #v(1fr)
        #if filled(value("year")){centered(value("year"))}
      ]),
      block(height:200mm,[
        #mark(29mm)
        #centered(title,size:15pt,bold:true)
        #v(1fr)
        #centered([Ph.D. Thesis],bold:true)
        #v(1fr)
        #if filled(candidate){centered([By]);v(4mm);centered(candidate,bold:true)}
        #if filled(value("department")){centered(value("department"))}
        #v(1fr)
        #if filled(guide) or filled(joint) or filled(joint2){
          centered([Under the Supervision of])
          v(5mm)
          supervisors()
        }
        #v(1fr)
        #centered(university)
        #centered([New Delhi])
        #if filled(value("month_year")){v(4mm);centered(value("month_year"))}
      ])
    ))
  }
  pagebreak(weak:true)
  {
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    block(stroke:.5pt,inset:6mm,width:100%,height:230mm,[
      #centered(title,size:15pt,bold:true)
      #v(6mm)
      #centered([Thesis submitted to],bold:true)
      #v(1fr)
      #mark(30mm)
      #v(1fr)
      #centered([In partial fulfillment of the requirements of the award of the Degree of Doctor of Philosophy])
      #v(7mm)
      #if filled(value("subject")){centered(value("subject"))}
      #v(1fr)
      #if filled(candidate){centered([By]);centered(candidate,bold:true)}
      #v(1fr)
      #if filled(guide) or filled(joint) or filled(joint2){
        centered([Under the Supervision of])
        v(5mm)
        supervisors()
      }
      #v(1fr)
      #if filled(value("department")){centered(value("department"))}
      #if filled(value("faculty")){centered(value("faculty"))}
      #centered(university)
      #centered([New Delhi])
    ])
  }
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  let front(label,body,outlined:false) = {
    pagebreak(weak:true)
    heading(numbering:none,outlined:outlined,label)
    body
  }
  let sign(person,label) = {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,line(length:45mm,stroke:.5pt))
    centered(person)
    centered(label)
  }
  if named and filled(candidate){
    front([Declaration],{
      if filled(slot("declaration")){slot("declaration")}else{
        [I, #candidate, student of Ph.D., hereby declare that #if filled(title){[the thesis titled #strong(title)]}else{[this thesis]}, submitted to #if filled(value("department")){[#value("department"), ]} Jamia Millia Islamia, New Delhi, in partial fulfilment of the requirement for the award of the degree of Doctor of Philosophy, has not previously formed the basis for any degree, diploma, associateship, fellowship or other similar title or recognition. I have fulfilled the requirements of the applicable Ph.D. Ordinance and declare that the work is free from plagiarism.]
      }
      v(30mm)
      grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,
        [Place & Date: New Delhi #if filled(value("date")){linebreak();value("date")}],
        sign(candidate,[Signature and name of the applicant]))
    })
    front([CERTIFICATE],{
      if filled(slot("certificate")){slot("certificate")}else{
        [On the basis of the declaration submitted by #candidate, student of Ph.D., I hereby certify that #if filled(title){[the thesis titled #strong(title)]}else{[this thesis]}, submitted to Jamia Millia Islamia, New Delhi, in partial fulfilment of the requirement for the award of the degree of Doctor of Philosophy, is an original contribution to existing knowledge and a faithful record of research carried out under my/our guidance and supervision.]
        parbreak()
        [To the best of my/our knowledge the work has not been submitted in part or full for any degree or diploma to another institution and is free from plagiarism.]
      }
      v(20mm)
      if filled(value("date")){[Place & Date: New Delhi, #value("date")]}
      let sigs=((guide,[Supervisor]),(joint,[Co-Supervisor]),(joint2,[Co-Supervisor])).filter(x=>filled(x.first()))
      if sigs.len()>0{
        v(8mm)
        grid(columns:sigs.map(_=>1fr),column-gutter:6mm,align:center+top,..sigs.map(x=>sign(x.first(),x.last())))
      }else{v(8mm);sign("",[Supervisor])}
      v(16mm)
      sign(value("chair"),[Chairman DRC/CRC])
      v(14mm)
      sign(value("head"),[Head / Director / Dean])
    })
    if filled(slot("plagiarism_certificate")){
      front([PLAGIARISM VERIFICATION],slot("plagiarism_certificate"))
    }
  }
  let folio(n)=context align(center,move(dx:if dupl {if calc.odd(here().page()){-.25in}else{.25in}}else{-.25in},counter(page).display(n)))
  if filled(slot("abstract")) or filled(slot("body")) or (named and filled(slot("acknowledgements"))){
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",footer:folio("i"))
    set text(lang:native,dir:if native=="ur"{rtl}else{ltr})
    if named and filled(slot("dedication")){pagebreak(weak:true);align(center+horizon,slot("dedication"))}
    if named and filled(slot("acknowledgements")){front(tr([Acknowledgements],[आभार],[اظہار تشکر]),slot("acknowledgements"),outlined:true)}
    if filled(slot("abstract")){
      front(tr([Abstract],[संक्षिप्त शोध सार],[تلخیص]),{
        slot("abstract")
        if filled(meta.keywords){parbreak();[#strong(tr([Keywords:],[बीज शब्द:],[کلیدی الفاظ:])) #meta.keywords]}
      },outlined:true)
    }
    if native!="en" and filled(slot("abstract_en")){
      {
        set text(lang:"en",dir:ltr)
        front([Abstract],slot("abstract_en"),outlined:true)
      }
    }
    context {
      if query(heading.where(outlined:true)).len()>0{
        front(tr([Contents],[अनुक्रमणिका],[فہرست مضامین]),{
          set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
          outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em)
        })
      }
      if query(figure.where(kind:table)).len()>0{
        front(tr([List of Tables],[सारणियों की सूची],[فہرست جداول]),{
          set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
          outline(title:none,target:figure.where(kind:table))
        },outlined:true)
      }
      if query(figure.where(kind:image)).len()>0{
        front(tr([List of Figures],[चित्रों की सूची],[فہرست اشکال]),{
          set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
          outline(title:none,target:figure.where(kind:image))
        },outlined:true)
      }
    }
    if filled(slot("symbols")) or filled(slot("abbreviations")){
      front(tr([Abbreviations and Symbols],[संकेत एवं संक्षेपाक्षर],[اختصارات و علامات]),{
        if filled(slot("symbols")){slot("symbols")}
        if filled(slot("abbreviations")){parbreak();slot("abbreviations")}
      },outlined:true)
    }
  }
  if filled(slot("body")) or filled(slot("bibliography")) or filled(slot("appendix")){pagebreak(weak:true);counter(page).update(1)}
  set page(numbering:"1",footer:folio("1"))
  set text(lang:native,dir:if native=="ur"{rtl}else{ltr})
  set par(first-line-indent:18pt,leading:6pt,spacing:6pt,justify:true)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:10pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(align:start+top,inset:(x:5pt,y:4pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  let chapter(it)={
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("bibliography")){
    front(tr([References],[सहायक ग्रंथ सूची],[حوالہ جات]),{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      render-bib(slot("bibliography"),hanging-indent:.5in)
    },outlined:true)
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[परिशिष्ट],[ضمیمہ]))
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it)
    slot("appendix")
  }
  if named and filled(slot("publications")){front(tr([Publications],[प्रकाशन],[مطبوعات]),slot("publications"),outlined:true)}
  let fields=(("birth_date",[Date of birth]),("birth_place",[Place of birth]),("nationality",[Nationality]),("email",[Email]),("qualifications",[Academic qualifications]))
  if named and (filled(slot("profile")) or filled(slot("biography")) or fields.any(x=>filled(value(x.first())))){
    front(tr([Brief Profile],[संक्षिप्त परिचय],[مختصر تعارف]),{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      if filled(candidate){strong(candidate);parbreak()}
      for (key,label) in fields{
        if filled(value(key)){[#strong(label): #value(key)];parbreak()}
      }
      if filled(slot("profile")){slot("profile")}
      if filled(slot("biography")){parbreak();slot("biography")}
    },outlined:true)
  }
}
