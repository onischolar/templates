#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let ms=meta.lang_code=="ms"
  let t(m,e)=if ms{m}else{e}
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let p(k)=if named{g(k)}else{""}
  let author=if named and meta.authors.len() > 0{meta.authors.first().name}else{""}
  let degree=g("degree",d:"master")
  let phd=degree=="doctor"
  let partial=degree=="dissertation"
  let programme=if has(g("programme")){g("programme")}else if phd{t("Doktor Falsafah","Doctor of Philosophy")}else{t("Sarjana","Master’s Degree")}
  let university="Universiti Sultan Zainal Abidin"
  let app=t([Lampiran],[Appendix])
  let fs=12pt
  let single=1.8pt
  let lead=15.6pt
  let pitch=27.6pt
  let next()=pagebreak(weak:true)
  let hardcover=if phd{rgb("#142438")}else{rgb("#5B1424")}
  let gold=rgb("#D5BA6B")
  let supervisors=p("supervisors").split(";").map(str.trim).filter(has)
  let faculties=p("supervisor_faculties").split(";").map(str.trim)
  let line-if(v)=if has(v){v;parbreak()}
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,size:fs,top-edge:fs,bottom-edge:0pt,lang:meta.lang_code,region:"MY")
  set par(first-line-indent:0pt,leading:lead,spacing:2 * pitch - fs,justify:true)
  let cover-text(size,body,color:black)={
    set text(size:size,top-edge:size,weight:"bold",fill:color)
    set par(first-line-indent:0pt,leading:.15*size,spacing:.15*size,justify:false)
    align(center,body)
  }
  if g("export_part",d:"thesis")=="spine" {
    let w=int(g("spine_width",d:"30"))*1mm
    set page(width:w,height:297mm,margin:4mm,numbering:none,fill:hardcover)
    let spine=cover-text(18pt,color:gold,grid(columns:(1fr,1fr,auto),column-gutter:10mm,align:center+horizon,upper(author),upper(programme),g("year")))
    align(center+horizon,rotate(-90deg,reflow:true,block(width:246.2mm,spine)))
    return
  }
  set page(paper:"a4",margin:(x:1in,y:2in),numbering:none,fill:hardcover)
  cover-text(18pt,color:gold,{
      upper(meta.title)
      v(1fr)
      upper(author)
      v(1fr)
      line-if(upper(programme))
      line-if(upper(university))
      line-if(g("year"))
  })
  pagebreak()
  set page(paper:"a4",margin:(left:1.5in,top:1in,bottom:1in,right:1in),numbering:none,fill:white)
  v(1pt)
  pagebreak()
  cover-text(14pt,{
      if named{image("assets/logo.png",width:69.25mm,alt:"Universiti Sultan Zainal Abidin logo and wordmark")}else{box(width:69.25mm,height:69.25mm*226/600)}
      v(8mm)
      upper(meta.title)
      v(1fr)
      upper(author)
      v(1fr)
      if partial{t([Disertasi dikemukakan bagi memenuhi sebahagian daripada syarat penganugerahan ijazah],[Dissertation submitted in partial fulfilment of the requirement for the degree of])}
      else{t([Tesis dikemukakan bagi memenuhi syarat penganugerahan ijazah],[Thesis submitted in fulfilment of the requirement for the degree of])}
      parbreak()
      programme
      if has(g("faculty")){parbreak();g("faculty")}
      parbreak()
      university
      v(12pt)
      line-if(g("year"))
  })
  let substantive=("body","abstract","abstract-ms","abstract-en","appendix","figures","tables","bibliography","bib_manual","cases","statutes","abbreviations","symbols","glossary","publications","biography","approval","declaration","acknowledgements","supervisor_declaration").any(k=>has(s(k)))
  if not substantive and not has(author) {return}
  next()
  counter(page).update(1)
  set page(numbering:"i",footer:context align(center,text(size:12pt,counter(page).display("i"))),footer-descent:1in - 15mm - fs)
  show heading:set text(size:fs,top-edge:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let front(c,listed:true)={
    show heading:set block(width:100%,sticky:true,above:0pt,below:27.6pt)
    show heading:set align(center)
    heading(numbering:none,level:1,outlined:listed,c)
  }
  let section(c,v)=if has(v){front(c);v;next()}
  let abs(c,malay,title,keys)=if has(c){
    set text(lang:if malay{"ms"}else{"en"},region:"MY")
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
    front(if malay{[ABSTRAK]}else{[ABSTRACT]})
    if has(title){align(center,strong(upper(title)));v(pitch)}
    c
    if has(keys){parbreak();[#strong(if malay{[Kata kunci:]}else{[Keywords:]}) #keys]}
    next()
  }
  let merge-abstract(a,b)=if has(a) and has(b) and a!=b{[#a#parbreak()#b]}else if has(a){a}else{b}
  let first=if ms{merge-abstract(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
  let second=if not ms{merge-abstract(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
  let keys=meta.at("keywords_list",default:()).join(", ")
  abs(first,true,if ms{meta.title}else{g("translated_title")},if ms{keys}else{g("translated_keywords")})
  abs(second,false,if ms{g("translated_title")}else{meta.title},if ms{g("translated_keywords")}else{keys})
  let signer(name,date,role:none)=align(right,{
    line(length:65mm,stroke:.4pt)
    line-if(name)
    if has(role){role;parbreak()}
    if has(date){[#t([Tarikh:],[Date:]) #date]}
  })
  if named {
    {set par(leading:single,spacing:single,first-line-indent:0pt);section(t([PENGHARGAAN],[ACKNOWLEDGEMENT]),s("acknowledgements"))}
    if has(s("approval")) or has(p("viva_date")) or has(p("chairperson")) or has(p("internal_examiner")) or has(p("external_examiner")){
      set par(first-line-indent:0pt,leading:single,spacing:5pt,justify:true)
      front(t([PENGESAHAN],[APPROVAL]))
      if has(s("approval")){s("approval")}else{
        if has(p("viva_date")) and has(author){
          t([Saya mengesahkan bahawa Jawatankuasa Peperiksaan telah bersidang pada #p("viva_date") untuk menjalankan peperiksaan akhir #author bagi tesis bertajuk “#meta.title” mengikut peraturan yang diluluskan oleh Senat #university. Jawatankuasa mengesyorkan calon dianugerahkan ijazah #programme. Ahli-ahli Jawatankuasa Peperiksaan adalah seperti berikut:],[I certify that an Examination Committee has met on #p("viva_date") to conduct the final examination of #author on the thesis entitled “#meta.title” in accordance with the regulations approved by the Senate of #university. The Committee recommends that the candidate be awarded the degree of #programme. The members of the Examination Committee are as follows:])
          parbreak()
        }
        for (key,role) in (("chairperson",t([Pengerusi],[Chairperson])),("internal_examiner",t([Pemeriksa Dalam],[Internal Examiner])),("external_examiner",t([Pemeriksa Luar],[External Examiner]))){
          if has(p(key)){block(width:100%,above:8pt,below:6pt,sticky:true,[#strong(p(key)) \ (#role)]);parbreak()}
        }
        v(15mm)
        signer(p("dean"),p("approval_date"),role:[#t([Dekan Sekolah Pengajian Siswazah],[Dean of Graduate School]) \ #university])
      }
      next()
    }
    if has(s("declaration")) or has(author){
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
      front(t([PERAKUAN CALON],[DECLARATION BY CANDIDATE]))
      if has(s("declaration")){s("declaration")}else{
        t([Saya dengan ini mengaku bahawa tesis ini adalah hasil kerja asal saya kecuali petikan dan rujukan yang telah dinyatakan. Saya juga mengaku bahawa tesis ini tidak pernah atau sedang dikemukakan untuk ijazah lain di Universiti Sultan Zainal Abidin atau mana-mana institusi lain.],[I hereby declare that the thesis is based on my original work except for quotations and citations, which have been duly acknowledged. I also declare that it has not been previously or concurrently submitted for any other degree at Universiti Sultan Zainal Abidin or other institutions.])
      }
      v(16mm)
      signer(author,p("signed_date"))
      next()
    }
    if supervisors.len() > 0 or has(s("supervisor_declaration")){
      set par(first-line-indent:0pt,leading:single,spacing:8pt,justify:false)
      let caption=if supervisors.len() > 2{t([PERAKUAN JAWATANKUASA PENYELIAAN],[DECLARATION BY THE SUPERVISORY COMMITTEE])}else if supervisors.len() == 2{t([PERAKUAN PENYELIA-PENYELIA],[DECLARATION BY THE SUPERVISORS])}else{t([PERAKUAN PENYELIA],[DECLARATION BY THE SUPERVISOR])}
      front(caption)
      if has(s("supervisor_declaration")){s("supervisor_declaration")}else{
        t([Dengan ini disahkan bahawa penyelidikan dan penulisan tesis ini adalah di bawah penyeliaan kami.],[This is to confirm that the research conducted and the writing of this thesis was under #if supervisors.len() > 1 { [our] } else { [my] } supervision.])
      }
      for (i,v) in supervisors.enumerate(){
        block(width:100%,sticky:true,above:10mm,{
          grid(columns:(52mm,5mm,1fr),column-gutter:2mm,row-gutter:9pt,align:left+top,
            t([Tandatangan],[Signature]),[:],line(length:62mm,stroke:.4pt),
            if i==0{t([Nama Penyelia Utama],[Name of Main Supervisor])}else{t([Nama Penyelia Bersama],[Name of Co-Supervisor])},[:],v,
            t([Fakulti],[Faculty]),[:],faculties.at(i,default:""))
        })
      }
      next()
    }
  }
  let outline-section(c,b)={
    front(c)
    set par(first-line-indent:0pt,leading:single,spacing:7pt,justify:false)
    b
    next()
  }
  let toc(c)=outline-section(c,{
    align(right,strong(t([Halaman],[Page])))
    show outline.entry:e=>link(e.element.location(),block(width:100%,inset:(left:(e.level - 1)*7mm),above:if e.level==1{7pt}else{0pt},below:2pt,grid(columns:(1fr,auto),column-gutter:8pt,align:(left+top,right+top),[#if e.element.supplement==app and e.level==1{[#upper(app) ]}#e.prefix() #if e.level==1 and e.element.numbering!=none{upper(e.body())}else{e.body()}],e.page())))
    outline(title:none,depth:4)
  })
  let listing(c,target,appendices:false)=context if query(target).len() > 0{
    outline-section(c,{
      show outline.entry:e=>link(e.element.location(),block(width:100%,above:4pt,below:2pt,grid(columns:(1fr,auto),column-gutter:8pt,align:(left+top,right+top),[#if appendices{[#app ]}#e.prefix() #e.body()],e.page())))
      outline(title:none,target:target)
    })
  }
  if substantive{
    toc(t([ISI KANDUNGAN],[TABLE OF CONTENTS]))
    listing(t([SENARAI JADUAL],[LIST OF TABLES]),figure.where(kind:table))
    listing(t([SENARAI RAJAH],[LIST OF FIGURES]),figure.where(kind:image))
    listing(t([SENARAI LAMPIRAN],[LIST OF APPENDICES]),heading.where(supplement:app),appendices:true)
    section(t([SENARAI KES],[LIST OF CASES]),s("cases"))
    section(t([SENARAI STATUT],[LIST OF STATUTES]),s("statutes"))
    section(t([SENARAI SINGKATAN],[LIST OF ABBREVIATIONS]),s("abbreviations"))
    section(t([SENARAI SIMBOL],[LIST OF SYMBOLS]),s("symbols"))
    section(t([GLOSARI],[GLOSSARY]),s("glossary"))
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,text(size:12pt,counter(page).display("1"))),footer-descent:1in - 15mm - fs)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>if ns.pos().len() == 1{[#t("BAB","CHAPTER") #ns.pos().first()]}else{numbering("1.1",..ns.pos())},supplement:t([Bahagian],[Section]))
  show heading.where(level:1):set heading(supplement:none)
  show heading:set block(width:100%,sticky:true,above:2 * pitch - fs,below:lead)
  show heading.where(level:1):set block(above:0pt,below:pitch)
  show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,{
    if h.numbering!=none{context counter(heading).display(h.numbering);parbreak();v(pitch)}
    upper(h.body)
  }))
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:single)
  show figure.where(kind:table):set figure(supplement:t([Jadual],[Table]))
  show figure.where(kind:image):set figure(supplement:t([Rajah],[Figure]))
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure:set block(above:pitch,below:pitch)
  set table(align:left+top)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  let reset()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    counter(footnote).update(0)
  }
  let render-chapters(b,appendix:false)={
    let rest=()
    let seen=false
    let blank(x)=x in ([],[ ]) or x.func()==parbreak
    for x in b.at("children",default:(b,)){
      if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
        let last=rest.enumerate().filter(q=>not blank(q.last())).last(default:none)
        let marks=if last!=none and last.last().func()==(context []).func(){rest.slice(last.first())}else{()}
        if marks.len() > 0{rest=rest.slice(0,last.first())}
        if seen or rest.any(x=>not blank(x)){
          rest.join()
          next()
        }
        reset()
        marks.join()
        x
        seen=true
        rest=()
      }else{rest.push(x)}
    }
    if appendix and not seen{reset();heading(level:1,[])}
    rest.join()
  }
  if has(s("body")){render-chapters(s("body"))}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    front(t([RUJUKAN],[REFERENCES]))
    set par(first-line-indent:0pt,leading:single,spacing:lead)
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len() == 1{numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())},supplement:app)
    show heading.where(level:1):set heading(supplement:app)
    show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,context [#upper(app) #counter(heading).display(h.numbering) #upper(h.body)]))
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    render-chapters(s("appendix"),appendix:true)
  }
  if named and has(s("publications")){next();front(t([SENARAI PENERBITAN],[LIST OF PUBLICATIONS]));s("publications")}
  if named and has(s("biography")){next();front(t([BIODATA CALON],[CANDIDATE BIODATA]));set par(leading:single,spacing:single);s("biography")}
  if substantive{pagebreak();set page(numbering:none,footer:none);v(1pt)}
}
