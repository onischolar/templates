#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let ms=meta.lang_code=="ms"
  let l(m,e)=if ms{m}else{e}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let mode=g("degree",d:"phd")
  let deg=if has(g("degree_name")){g("degree_name")}else{(phd:"Doctor of Philosophy",dmgmt:"Doctor of Management",master:"Master’s Degree",mixed:"Master’s Degree").at(mode)}
  let mixed=mode=="mixed"
  let font=("Times New Roman",)+latin-serif
  let next()=pagebreak(weak:true)
  let lead=15.6pt
  let single=1.8pt
  show: oni-academic-defaults.with(continued:(none,l("(Sambungan)","(Continued)"),l("(Sambungan)","(Continued)")),repeat-caption:true)
  show: oni-figures
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  set text(font:font,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:25mm,y:25mm),numbering:none)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  // Bound cover, colour varies by degree.
  set page(fill:(phd:rgb("#741f36"),dmgmt:rgb("#a21b24"),master:rgb("#17563a"),mixed:rgb("#10213a")).at(mode))
  align(center,{
    set text(fill:rgb("#f3d47c"),size:16pt,top-edge:16pt)
    set par(leading:3pt,spacing:3pt)
    v(1fr)
    text(size:16pt,top-edge:16pt,weight:"bold",upper(meta.title))
    v(2fr)
    if has(a){text(size:16pt,top-edge:16pt,weight:"bold",upper(a))}
    v(1fr)
    text(size:16pt,top-edge:16pt,weight:"bold",upper(deg))
    parbreak()
    text(size:16pt,top-edge:16pt,weight:"bold",[UNIVERSITI UTARA MALAYSIA])
    if has(g("month_year")){parbreak();g("month_year")}
    v(8mm)
  })
  next()
  set page(fill:white)
  // Printed binding uses an unnumbered leaf before title.
  v(1pt)
  pagebreak()
  align(center,{
    v(10mm)
    strong(upper(meta.title))
    v(1fr)
    if has(a){[By];parbreak();v(8pt);strong(upper(a))}
    v(1fr)
    strong([#if mixed{[Dissertation Submitted to]}else{[Thesis Submitted to]} \ College of Business \ Universiti Utara Malaysia, \ #if mixed{[in Partial Fulfillment of the Requirement for the #deg]}else{[in Fulfillment of the Requirement for the Degree of #deg]}])
    v(10mm)
  })
  next()
  counter(page).update(2)
  set page(numbering:"i",number-align:bottom+center)
  let front(t)={
    show heading:set text(weight:"bold",size:12pt,top-edge:12pt)
    show heading:set block(width:100%,sticky:true,above:0pt,below:18pt)
    show heading.where(level:1):it=>align(center,it.body)
    heading(numbering:none,level:1,t)
  }
  if named and (has(a) or has(s("approval"))){
    set par(leading:single,spacing:5pt)
    grid(columns:(24mm,1fr),align:center+horizon,
      image("assets/logo.png",width:18mm,alt:"Universiti Utara Malaysia emblem"),
      strong([Kolej Perniagaan \ (College of Business) \ Universiti Utara Malaysia]))
    v(7mm)
    front([PERAKUAN KERJA TESIS / DISERTASI])
    align(center,emph[(Certification of thesis / dissertation)])
    [Kami, yang bertandatangan, memperakukan bahawa \ #emph[We, the undersigned, certify that]]
    v(6mm)
    align(center,strong(upper(a)))
    line(length:100%,stroke:.5pt)
    [calon untuk ijazah (candidate for the degree of): #strong(upper(deg))]
    parbreak()
    [telah mengemukakan tesis / disertasi yang bertajuk: \ #emph[has presented the thesis / dissertation of the following title:]]
    v(8mm)
    align(center,strong(upper(meta.title)))
    line(length:100%,stroke:.5pt)
    align(center,[seperti yang tercatat di muka surat tajuk dan kulit tesis / disertasi.])
    [Bahawa tesis/disertasi tersebut boleh diterima dari segi bentuk serta kandungan dan meliputi bidang ilmu dengan memuaskan, sebagaimana yang ditunjukkan oleh calon dalam ujian lisan yang diadakan pada:]
    parbreak()
    emph[That the thesis/dissertation is acceptable in form and content and displays a satisfactory knowledge of the field of study as demonstrated by the candidate through an oral examination held on:]
    parbreak()
    priv("defense_date")
    if has(s("approval")){parbreak();s("approval")}
    let row(t,n)=if has(n){grid(columns:(40mm,1fr,30mm),align:left+bottom,column-gutter:4mm,t,block(width:100%,{n;v(6mm)}),line(length:100%,stroke:.5pt))}
    row([Pengerusi Viva \ #emph[(Chairman for Viva)]],priv("chair"))
    row([Pemeriksa Luar \ #emph[(External Examiner)]],priv("external"))
    row([Pemeriksa Dalam \ #emph[(Internal Examiner)]],priv("internal"))
    row([Penyelia \ #emph[(Supervisor)]],priv("advisor"))
    row([Penyelia Bersama \ #emph[(Co-supervisor)]],priv("coadvisor"))
    next()
  }
  if named and (has(a) or has(s("permission"))){
    front(l([KEBENARAN PENGGUNAAN],[PERMISSION TO USE]))
    set par(leading:single,spacing:9pt,justify:true)
    if has(s("permission")){s("permission")}else{
      let work=if mixed{"dissertation/project paper"}else{"thesis"}
      let work-ms=if mixed{"disertasi/kertas projek"}else{"tesis"}
      if ms{
        [Dengan mengemukakan #work-ms ini #if mixed{[sebagai memenuhi sebahagian syarat]}else{[sebagai memenuhi syarat]} ijazah pascasiswazah Universiti Utara Malaysia (UUM), saya bersetuju bahawa Perpustakaan universiti ini boleh menyediakannya untuk pemeriksaan. Saya juga bersetuju bahawa kebenaran menyalin #work-ms ini dalam apa jua cara, secara keseluruhan atau sebahagian, untuk tujuan ilmiah boleh diberikan oleh penyelia saya atau, sekiranya mereka tiada, oleh Pengarah Unit Pengajian Pascasiswazah, Kolej Perniagaan, tempat saya menyiapkan #work-ms ini. Sebarang penyalinan, penerbitan atau penggunaan #work-ms ini atau sebahagiannya untuk keuntungan kewangan tidak dibenarkan tanpa kebenaran bertulis saya. Penghargaan sewajarnya hendaklah diberikan kepada saya dan UUM bagi sebarang penggunaan ilmiah bahan dalam #work-ms saya.]
        parbreak()
        [Permohonan untuk menyalin atau menggunakan bahan dalam #work-ms ini, secara keseluruhan atau sebahagian, hendaklah ditujukan kepada:]
      }else{
        [In presenting this #work in #if mixed{[partial fulfillment]}else{[fulfillment]} of the requirements for a Post Graduate degree from the Universiti Utara Malaysia (UUM), I agree that the Library of this university may make it freely available for inspection. I further agree that permission for copying this #work in any manner, in whole or in part, for scholarly purposes may be granted by my supervisor(s) or in their absence, by the Director of Postgraduate Studies Unit, College of Business where I did my #work. It is understood that any copying or publication or use of this #work or parts of it for financial gain shall not be allowed without my written permission. It is also understood that due recognition shall be given to me and to the UUM in any scholarly use which may be made of any material in my #work.]
        parbreak()
        [Request for permission to copy or to make other use of materials in this #work in whole or in part should be addressed to:]
      }
      v(8mm)
      align(center,[Dean of Othman Yeop Abdullah Graduate School of Business \ Universiti Utara Malaysia \ 06010 UUM Sintok \ Kedah Darul Aman])
    }
    next()
  }
  let explicit=s(if ms{"abstract-ms"}else{"abstract-en"})
  let main=if has(s("abstract")) and has(explicit) and explicit!=s("abstract"){s("abstract")+parbreak()+explicit}else if has(s("abstract")){s("abstract")}else{explicit}
  let other=s(if ms{"abstract-en"}else{"abstract-ms"})
  let abs(c,local)=if has(c){
    let isms=if local{ms}else{not ms}
    front(if isms{[ABSTRAK]}else{[ABSTRACT]})
    set text(lang:if isms{"ms"}else{"en"})
    set par(leading:single,spacing:single,justify:true)
    c
    let k=if local{g("keywords_list",d:()).join(", ")}else{g("keywords_other")}
    if has(k){parbreak();v(6pt);[#strong(if isms{[Kata Kunci:]}else{[Keywords:]}) #k]}
    next()
  }
  abs(main,true)
  abs(other,false)
  if named and (has(a) or has(s("declaration")) or has(s("publications")) or has(s("conferences"))){
    front(l([PENGAKUAN],[DECLARATION]))
    set par(leading:lead,spacing:lead,justify:true)
    if has(s("declaration")){s("declaration")}else{
      l([Saya mengesahkan bahawa kecuali penghargaan sewajarnya telah diberikan, karya ini adalah hasil penulis seorang diri; karya ini belum pernah dikemukakan sebelum ini, secara keseluruhan atau sebahagian, untuk layak memperoleh sebarang anugerah akademik lain; kandungan tesis ini adalah hasil kerja yang telah dijalankan sejak tarikh permulaan rasmi program penyelidikan yang diluluskan; dan segala kerja penyuntingan, berbayar atau tidak berbayar, yang dijalankan oleh pihak ketiga telah diakui.],[I certify that except where due acknowledgement has been made, the work is that of the author alone; the work has not been submitted previously, in whole or in part, to qualify for any other academic award; the content of the thesis is the result of work which has been carried out since the official commencement date of the approved research program; and any editorial work, paid or unpaid, carried out by a third party is acknowledged.])
    }
    if has(s("publications")){v(15pt);strong(l([SENARAI PENERBITAN],[LIST OF PUBLICATIONS]));parbreak();s("publications")}
    if has(s("conferences")){v(15pt);strong(l([SENARAI PERSIDANGAN],[LIST OF CONFERENCES]));parbreak();s("conferences")}
    next()
  }
  if named and has(s("acknowledgements")){front(l([PENGHARGAAN],[ACKNOWLEDGEMENTS]));s("acknowledgements");next()}
  if has(s("body")){
    front(l([ISI KANDUNGAN],[TABLE OF CONTENTS]))
    set par(first-line-indent:0pt,leading:single,spacing:6pt)
    outline(title:none,depth:3,indent:10mm)
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t);outline(title:none,target:target);next()}
  listing(l([SENARAI JADUAL],[LIST OF TABLES]),figure.where(kind:table))
  listing(l([SENARAI RAJAH],[LIST OF FIGURES]),figure.where(kind:image))
  if has(s("abbreviations")){front(l([SENARAI SINGKATAN],[LIST OF ABBREVIATIONS]));s("abbreviations");next()}
  counter(page).update(1)
  set page(numbering:"1",footer:context if counter(page).get().first()!=1{align(center,counter(page).display("1"))})
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1",supplement:l([Bab],[Chapter]))
  show heading:set text(weight:"bold",size:12pt,top-edge:12pt)
  show heading:set par(leading:single,spacing:single,justify:false)
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:15.6pt)
  show heading.where(level:1):it=>{
    next()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    counter(footnote).update(0)
    align(center,context [#strong(upper(l([BAB],[CHAPTER]))) #counter(heading).display("1") \ #upper(it.body)])
  }
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:6pt)
  show figure.where(kind:table):set figure(supplement:l([Jadual],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Rajah],[Figure]))
  show figure:set block(above:27.6pt,below:27.6pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(left,[#it.supplement #it.counter.display(it.numbering) \ #emph(it.body)]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set text(size:11pt,top-edge:11pt)
  show table.cell:set par(leading:1.65pt,spacing:1.65pt,justify:false)
  show table.cell.where(y:0):set text(weight:"bold")
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  set footnote(numbering:"I")
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):it=>block(inset:(left:12.5mm,right:12.5mm),{
    set par(leading:single,spacing:single)
    it.body
    if it.attribution!=none{it.attribution}
  })
  if has(s("introduction")){heading(level:1,l([PENGENALAN],[INTRODUCTION]));s("introduction")}
  s("body")
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(level:1,l([KESIMPULAN DAN CADANGAN],[CONCLUSION AND RECOMMENDATION]));s("conclusion")}
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    front(l([RUJUKAN],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):it=>{
      next()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(footnote).update(0)
      context [#l([Lampiran],[Appendix]) #counter(heading).display("A"): #it.body]
    }
    set par(leading:single,spacing:single)
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  next()
  set page(numbering:none,footer:none)
  v(1pt)
}
