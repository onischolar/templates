#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let el=meta.at("lang",default:"el").starts-with("el")
  let l(g,e)=if el{g}else{e}
  let author=if not meta.is_blind{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=if p("degree")=="bachelor"{l("Πτυχιακή Εργασία","Undergraduate Thesis")}else{l("Διπλωματική Εργασία","Master Thesis")}
  let font=("Times New Roman",)+latin-serif
  set text(font:font,size:12pt,lang:l("el","en"),top-edge:1em,bottom-edge:0pt)
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:14.7pt)
  set page(paper:"a4",margin:25.4mm,numbering:none)
  let centerline(x,size:12pt,weight:"regular")=block(width:100%,{
    set par(justify:false,first-line-indent:0pt,leading:4pt)
    align(center,text(size:size,weight:weight,x))
  })
  {
    centerline(image("hou-logo.png",width:65mm,alt:"Hellenic Open University"),size:12pt)
    v(12mm)
    if has(p("school")){centerline(p("school"),size:20pt)}
    if has(p("program")){centerline(p("program"),size:18pt)}
    v(18mm)
    centerline(degree,size:16pt)
    centerline(meta.title,size:16pt)
    v(6mm)
    if has(author){centerline(author,size:14pt)}
    if not meta.is_blind and has(p("supervisor")){centerline([#l("Επιβλέπων καθηγητής/Επιβλέπουσα καθηγήτρια","Supervisor"): #p("supervisor")])}
    v(1fr)
    if has(p("month_year")){centerline([#l("Πάτρα","Patras"), #p("month_year")],size:14pt)}
  }
  let more=("abstract","abstract-en","abstract-el","introduction","body","conclusion","bibliography","appendix","abbreviations","acknowledgements","dedication").any(k=>has(s(k)))
  if more{
    pagebreak(weak:true)
    v(1fr)
    text(size:10pt,{
      if el{[
        Η παρούσα εργασία αποτελεί πνευματική ιδιοκτησία του/της φοιτητή/φοιτήτριας («συγγραφέας/δημιουργός») που την εκπόνησε. Στο πλαίσιο της πολιτικής ανοικτής πρόσβασης ο συγγραφέας/δημιουργός εκχωρεί στο ΕΑΠ, μη αποκλειστική άδεια χρήσης του δικαιώματος αναπαραγωγής, προσαρμογής, δημόσιου δανεισμού, παρουσίασης στο κοινό και ψηφιακής διάχυσής τους διεθνώς, σε ηλεκτρονική μορφή και σε οποιοδήποτε μέσο, για διδακτικούς και ερευνητικούς σκοπούς, άνευ ανταλλάγματος και για όλο το χρόνο διάρκειας των δικαιωμάτων πνευματικής ιδιοκτησίας. Η ανοικτή πρόσβαση στο πλήρες κείμενο για μελέτη και ανάγνωση δεν σημαίνει καθ’ οιονδήποτε τρόπο παραχώρηση δικαιωμάτων διανοητικής ιδιοκτησίας του συγγραφέα/δημιουργού ούτε επιτρέπει την αναπαραγωγή, αναδημοσίευση, αντιγραφή, αποθήκευση, πώληση, εμπορική χρήση, μετάδοση, διανομή, έκδοση, εκτέλεση, «μεταφόρτωση» (downloading), «ανάρτηση» (uploading), μετάφραση, τροποποίηση με οποιονδήποτε τρόπο, τμηματικά ή περιληπτικά της εργασίας, χωρίς τη ρητή προηγούμενη έγγραφη συναίνεση του συγγραφέα/δημιουργού. Ο συγγραφέας/δημιουργός διατηρεί το σύνολο των ηθικών και περιουσιακών του δικαιωμάτων.
      ]}else{[
        Theses / Dissertations remain the intellectual property of students (“authors/creators”), but in the context of open access policy they grant to the HOU a non-exclusive license to use the right of reproduction, customisation, public lending, presentation to an audience and digital dissemination thereof internationally, in electronic form and by any means for teaching and research purposes, for no fee and throughout the duration of intellectual property rights. Free access to the full text for studying and reading does not in any way mean that the author/creator shall allocate his/her intellectual property rights, nor shall he/she allow the reproduction, republication, copy, storage, sale, commercial use, transmission, distribution, publication, execution, downloading, uploading, translating, modifying in any way, of any part or summary of the dissertation, without the explicit prior written consent of the author/creator. Creators retain all their moral and property rights.
      ]}
    })
    pagebreak(weak:true)
    v(15mm)
    centerline(meta.title,size:16pt)
    if has(author){centerline(author,size:14pt)}
    v(12mm)
    centerline(l("Επιτροπή Επίβλεψης Πτυχιακής / Διπλωματικής Εργασίας","Thesis Supervising Committee"),size:14pt,weight:"bold")
    if not meta.is_blind{
      if has(p("supervisor")){centerline(p("supervisor"))}
      if has(p("committee")){for member in p("committee").split("\n"){centerline(member)}}
    }
    v(1fr)
    if has(p("month_year")){centerline([#l("Πάτρα","Patras"), #p("month_year")])}
    pagebreak(weak:true)
  }
  if more{
    set page(numbering:"i",header:{
      set par(justify:false,leading:1pt,spacing:0pt)
      grid(columns:(31.1mm,1fr),column-gutter:4mm,align:(left+top,left+top),
        image("hou-logo.png",width:31.1mm,height:12.1mm,fit:"contain",alt:"Hellenic Open University"),
        text(style:"italic",size:12pt,[#author #if has(author) and has(meta.title){[— ]}#meta.title]))
    },footer:context {
      set text(size:10pt)
      set par(justify:false)
      [#degree #h(1fr) #counter(page).display("i")]
    })
    counter(page).update(4)
    set heading(numbering:none)
    show heading:set text(size:16pt,weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
    show heading:set block(sticky:true,above:0pt,below:18pt)
    let front(title,body)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,title)
      body
    }
    if not meta.is_blind and (has(s("dedication")) or has(s("acknowledgements"))){
      if has(s("dedication")){align(right,s("dedication"))}
      if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    }
    let primary-abstract=(s("abstract"),s(if el{"abstract-el"}else{"abstract-en"})).filter(has).join(parbreak())
    if has(primary-abstract) or meta.keywords_list.len()>0 {
      front(l("Περίληψη","Abstract"),{
        primary-abstract
        if meta.keywords_list.len()>0 {parbreak();strong(l("Λέξεις – Κλειδιά","Keywords"));parbreak();meta.keywords_list.join(", ")}
      })
    }
    let translated=if el{s("abstract-en")}else{s("abstract-el")}
    let trtitle=if el{p("title_en")}else{p("title_el")}
    let trname=if el{p("author_en")}else{p("author_el")}
    let trkeys=if el{p("keywords_en")}else{p("keywords_el")}
    if has(translated) or has(trtitle) or has(trkeys){
      pagebreak(weak:true)
      set text(lang:l("en","el"))
      if has(trtitle){centerline(trtitle,size:16pt)}
      if not meta.is_blind and has(trname){centerline(trname,size:14pt)}
      heading(level:1,numbering:none,l("Abstract","Περίληψη"))
      translated
      if has(trkeys){parbreak();strong(l("Keywords","Λέξεις – Κλειδιά"));parbreak();trkeys}
    }
    pagebreak(weak:true)
    outline(title:l("Περιεχόμενα","Contents"),depth:4)
    context if query(figure.where(kind:image,outlined:true)).len()>0{front(l("Κατάλογος Εικόνων / Σχημάτων","List of Figures"),outline(title:none,target:figure.where(kind:image,outlined:true)))}
    context if query(figure.where(kind:table,outlined:true)).len()>0{front(l("Κατάλογος Πινάκων","List of Tables"),outline(title:none,target:figure.where(kind:table,outlined:true)))}
    if has(s("abbreviations")){front(l("Συντομογραφίες & Ακρωνύμια","Abbreviations & Acronyms"),s("abbreviations"))}
    pagebreak(weak:true)
    set page(numbering:"1",footer:context {set text(size:10pt);[#degree #h(1fr) #counter(page).display("1")]})
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show ref:it=>{
      let e=it.element
      if e!=none and e.func()==heading and e.numbering=="A.1"{
        link(it.target,[#l("Παράρτημα","Appendix") #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
      }else{it}
    }
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:41.4pt,below:12pt)
    show heading.where(level:3):set text(size:12pt)
    show heading.where(level:3):set block(above:20.7pt,below:6pt)
    show heading.where(level:4):set text(size:12pt,style:"italic")
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:4):set block(above:20.7pt,below:6pt)
    show heading.where(level:1,numbering:"1.1"):it=>{pagebreak(weak:true);it}
    show figure.where(kind:image):set figure(supplement:l("Εικόνα","Figure"),numbering:n=>[#counter(heading).get().first().#n])
    show figure.where(kind:table):set figure(supplement:l("Πίνακας","Table"),numbering:n=>[#counter(heading).get().first().#n])
    show figure.where(kind:table):set figure.caption(position:bottom)
    show figure.caption:set text(size:10pt,weight:"bold")
    show figure.caption:set align(center)
    show figure.caption:set block(width:100%,sticky:true,above:6pt,below:12pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:2pt)
    set table(align:center+horizon)
    show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(justify:true,first-line-indent:0pt,leading:1.5pt)
    show raw.where(block:true):set text(font:("Courier New",)+mono-stack,size:10pt)
    set math.equation(numbering:"(1)")
    show heading.where(level:1,numbering:"1.1"):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      it
    }
    if has(s("introduction")){heading(level:1,l("Εισαγωγή","Introduction"));s("introduction")}
    s("body")
    if has(s("conclusion")){heading(level:1,l("Συμπεράσματα","Conclusions"));s("conclusion")}
    if has(s("bibliography")){pagebreak(weak:true);heading(level:1,numbering:none,l("Βιβλιογραφία","References"));set par(justify:false);s("bibliography")}
    if has(s("appendix")){
      pagebreak(weak:true)
      set page(numbering:"i",footer:context {set text(size:10pt);[#degree #h(1fr) #counter(page).display("i")]})
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show heading.where(level:1,numbering:"A.1"):it=>{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      let app(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:app)
      show figure.where(kind:table):set figure(numbering:app)
      set math.equation(numbering:n=>[(#app(n))])
      s("appendix")
    }
    pagebreak(weak:true)
    set page(numbering:"i",footer:context {set text(size:10pt);[#degree #h(1fr) #counter(page).display("i")]})
    heading(level:1,numbering:none,outlined:false,l("Υπεύθυνη Δήλωση Συγγραφέα","Author’s Statement"))
    if el{[
      Δηλώνω ρητά ότι, σύμφωνα με το άρθρο 8 του Ν.1599/1986, η παρούσα εργασία αποτελεί αποκλειστικά προϊόν προσωπικής μου εργασίας, δεν προσβάλλει κάθε μορφής δικαιώματα διανοητικής ιδιοκτησίας, προσωπικότητας και προσωπικών δεδομένων τρίτων, δεν περιέχει έργα/εισφορές τρίτων για τα οποία απαιτείται άδεια των δημιουργών/δικαιούχων και δεν είναι προϊόν μερικής ή ολικής αντιγραφής, οι πηγές δε που χρησιμοποιήθηκαν περιορίζονται στις βιβλιογραφικές αναφορές και μόνον και πληρούν τους κανόνες της επιστημονικής παράθεσης.
    ]}else{[
      I hereby expressly declare that, according to the article 8 of Law 1559/1986, this dissertation is solely the product of my personal work, does not infringe any intellectual property, personality and personal data rights of third parties, does not contain works/contributions from third parties for which the permission of the authors/beneficiaries is required, is not the product of partial or total plagiarism, and that the sources used are limited to the literature references alone and meet the rules of scientific citations.
    ]}
  }
}
