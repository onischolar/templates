#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(v)=v not in (none,"",[],[ ])
  let pl=meta.lang_code=="pl"
  let T(en,pol)=if pl{pol}else{en}
  let kind=meta.at("thesis_type",default:"master")
  let degree=if kind=="engineering"{T("ENGINEERING DIPLOMA THESIS","PRACA DYPLOMOWA INŻYNIERSKA")}else if kind=="project"{T("ENGINEERING DIPLOMA PROJECT","PROJEKT DYPLOMOWY INŻYNIERSKI")}else if kind=="bachelor"{T("BACHELOR’S THESIS","PRACA DYPLOMOWA LICENCJACKA")}else{T("MASTER’S THESIS","PRACA DYPLOMOWA MAGISTERSKA")}
  let cycle=if kind=="master"{T("master degree studies","studia drugiego stopnia")}else{T("bachelor degree studies","studia pierwszego stopnia")}
  let mode=if meta.at("study_mode",default:"full-time")=="part-time"{T("part-time","niestacjonarne")}else{T("full-time","stacjonarne")}
  let au=meta.authors
  let F=T("Fig.","Rys.")
  let TB=T("Table","Tabela")
  set document(title:meta.title,author:au.map(a=>a.name))
  set text(font:("Arial",)+latin-sans,size:10pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:12.5mm,all:true),leading:7.25pt,spacing:7.25pt)
  set page(paper:"a4",margin:(inside:25mm,outside:14mm,top:15mm,bottom:20mm),numbering:"1",number-align:center+bottom)
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:12pt,below:7.25pt)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:10pt,weight:"bold")
  show heading.where(level:3):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:1):it=>{show text:upper;it}
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  set math.equation(numbering:"(1)")
  let appword=T("Appendix","Dodatek")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let coverline(label,val)=if has(val){[#label: #val];parbreak()}
  let header()={
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    text(size:15pt,weight:"bold",fill:rgb("#183b64"),T("GDAŃSK UNIVERSITY OF TECHNOLOGY","POLITECHNIKA GDAŃSKA"))
    if has(g("faculty")){parbreak();text(fill:rgb("#183b64"),g("faculty"))}
  }
  let people()={
    let ids=g("student_ids").split(",")
    for (i,a) in au.enumerate(){
      coverline(T("Student’s name and surname","Imię i nazwisko studenta"),a.name)
      coverline(T("ID","Nr albumu"),ids.at(i,default:""))
      coverline(T("Cycle of studies","Poziom kształcenia"),cycle)
      coverline(T("Mode of study","Forma studiów"),mode)
      coverline(if has(g("interfaculty")){T("Interfaculty field of study","Międzywydziałowy kierunek studiów")}else{T("Field of study","Kierunek studiów")},g("program"))
      coverline(T("Realized at","Prowadzony przez"),g("interfaculty"))
      coverline(T("Specialization/profile","Specjalność/profil"),g("specialization"))
      v(10pt)
    }
  }
  let part=meta.at("export_part",default:"thesis")
  if part=="declaration"{
    header()
    v(14pt)
    heading(level:1,numbering:none,T("Declaration regarding the diploma thesis","Oświadczenie dotyczące pracy dyplomowej"))
    text(weight:"bold",meta.title)
    parbreak()
    people()
    s("declaration")
    if has(s("declaration")){v(30pt);align(right,line(length:60mm,stroke:.5pt));align(right,T("Date and signature","Data i podpis"))}
  }else{
    page(margin:(left:30.4mm,right:21mm,top:24mm,bottom:20mm),numbering:none)[
      #set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      #header()
      #v(18mm)
      #people()
      #v(1fr)
      #text(size:11pt,weight:"bold",degree)
      #v(13mm)
      #coverline(T("Title of the thesis","Tytuł pracy w języku polskim"),meta.title)
      #coverline(T("Title of the thesis (in Polish)","Tytuł pracy w języku angielskim"),g("other_title"))
      #v(15mm)
      #coverline(T("Supervisor","Opiekun pracy"),g("supervisor"))
      #v(1fr)
      #if has(s("declaration")){text(size:9pt,style:"italic",T([Export the separately submitted declaration with the Declaration option.],[Oświadczenie do oddzielnego złożenia można wyeksportować w opcji Oświadczenie.]))}
    ]
    let full=has(s("abstract")) or has(s("abstract-en")) or has(s("abbreviations")) or has(s("body")) or has(s("introduction")) or has(s("conclusion")) or has(s("bibliography")) or has(slots.at("bib_manual",default:none)) or has(s("appendix")) or has(s("figures")) or has(s("tables")) or has(s("figure-legends")) or has(s("acknowledgements"))
    if full{
      // Sample explicitly starts printed folio 3 after title page.
      counter(page).update(2)
      set page(footer:context if counter(page).get().first()>2{align(center,str(counter(page).get().first()))})
      pagebreak(to:"odd",weak:true)
      if has(s("abstract")){heading(numbering:none,outlined:false,T("Abstract","Streszczenie"));s("abstract")}
      if meta.keywords_list.len()>0{parbreak();[#text(weight:"bold",T("Keywords","Słowa kluczowe")): #meta.keywords_list.join(", ")]}
      if has(s("abstract-en")){heading(numbering:none,outlined:false,[Abstract]);s("abstract-en")}
      if pl and has(g("keywords_other")){parbreak();[*Keywords:* #g("keywords_other")]}
      if has(s("abstract")) or has(s("abstract-en")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
      if has(s("body")) or has(s("introduction")) or has(s("conclusion")) or has(s("appendix")){
        outline(title:T("TABLE OF CONTENTS","SPIS TREŚCI"),indent:auto)
        pagebreak(weak:true)
      }
      if has(s("abbreviations")){heading(numbering:none,T("LIST OF IMPORTANT SYMBOLS AND ABBREVIATIONS","WYKAZ WAŻNIEJSZYCH OZNACZEŃ I SKRÓTÓW"));s("abbreviations")}
      if has(s("introduction")){heading(T("Introduction and objectives of thesis","Wstęp i cel pracy"));s("introduction")}
      s("body")
      if has(s("conclusion")){heading(T("Summary","Podsumowanie"));s("conclusion")}
      if has(s("acknowledgements")){heading(numbering:none,T("Acknowledgements","Podziękowania"));s("acknowledgements")}
      s("figures")
      s("tables")
      s("figure-legends")
      let manual=slots.at("bib_manual",default:none)
      if has(manual) or has(s("bibliography")){
        heading(numbering:none,T("Bibliography","Wykaz literatury"))
        set par(first-line-indent:0pt)
          render-bib(slots.bibliography)
      }
      if has(s("appendix")){
        pagebreak(weak:true)
        counter(heading).update(0)
        set heading(numbering:app-heading,supplement:[#appword])
        let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
        show figure.where(kind:image):set figure(numbering:nr)
        show figure.where(kind:table):set figure(numbering:nr)
        set math.equation(numbering:n=>[(#nr(n))])
        show heading.where(level:1,numbering:app-heading):it=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          it
        }
        s("appendix")
      }
    }
  }
}
