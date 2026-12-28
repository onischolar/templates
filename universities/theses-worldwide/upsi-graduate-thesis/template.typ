#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let get(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let ms=meta.lang_code=="ms"
  let tr(m,e)=if ms{m}else{e}
  let deg=get("degree",d:"master-research")
  let doctor=deg in ("phd","edd","psy")
  let font=if get("font_style",d:"serif12")=="sans11"{("Arial",)+latin-sans}else{latin-serif}
  let fs=if get("font_style",d:"serif12")=="sans11"{11pt}else{12pt}
  let single=fs*.15
  let double=fs*1.3
  let pitch=fs+double
  let university=tr("UNIVERSITI PENDIDIKAN SULTAN IDRIS","SULTAN IDRIS EDUCATION UNIVERSITY")
  let candidate=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=if deg=="phd"{tr("DOKTOR FALSAFAH","DOCTOR OF PHILOSOPHY")}else if deg=="edd"{tr("DOKTOR PENDIDIKAN","DOCTOR OF EDUCATION")}else if deg=="psy"{tr("DOKTOR PSIKOLOGI","DOCTOR OF PSYCHOLOGY")}else{if has(get("programme")){tr("SARJANA ","MASTER’S IN ")+upper(get("programme"))}else{tr("SARJANA","MASTER’S")}}
  let mode=if deg=="master-mixed"{tr("MOD PENYELIDIKAN DAN KERJA KURSUS","RESEARCH AND COURSEWORK MODE")}else if deg=="master-coursework"{tr("MOD KERJA KURSUS","COURSEWORK MODE")}else{tr("MOD PENYELIDIKAN","RESEARCH MODE")}
  let chapter=tr("BAB","CHAPTER")
  let app=tr("Lampiran","Appendix")
  let bare-app=[#app#metadata("oni-bare-appendix")]
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if has(candidate){(candidate,)}else{()})
  set text(font:font,size:fs,lang:if ms{"ms"}else{"en"},region:"MY",top-edge:fs,bottom-edge:0pt,fill:black)
  set par(leading:double,spacing:double,first-line-indent:(amount:.5in,all:false),justify:true)
  set page(paper:"a4",margin:(left:1.5in,right:1in,y:2.35in),numbering:none)
  let cover(inner:false)={
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    set text(size:if inner{fs}else{18pt},top-edge:if inner{fs}else{18pt})
    align(center,{
      upper(meta.title)
      v(1fr)
      upper(candidate)
      if inner{
        v(.65fr)
        if doctor{tr("TESIS DIKEMUKAKAN BAGI MEMENUHI SYARAT UNTUK MEMPEROLEH IJAZAH ","THESIS PRESENTED TO QUALIFY FOR A ")+degree}else{
          tr("DISERTASI DIKEMUKAKAN BAGI MEMENUHI SYARAT UNTUK MEMPEROLEH IJAZAH ","DISSERTATION PRESENTED TO QUALIFY FOR A ")+degree
          linebreak()
          [(#mode)]
        }
      }
      v(1fr)
      if inner and has(get("faculty")){upper(get("faculty"));linebreak()}
      university
      v(fs)
      get("year")
    })
  }
  cover()
  next()
  cover(inner:true)
  next()
  set page(margin:(left:1.5in,right:1in,y:1in),numbering:"i",number-align:top+right,footer:[],header-ascent:24pt,header:context{
    set text(font:font,size:fs,top-edge:fs)
    align(right,if query(metadata.where(value:"upsi-first-prelim")).any(m=>m.location().page()==here().page()){[ii]}else{counter(page).display("i")})
  })
  counter(page).update(2)
  metadata("upsi-first-prelim")
  let front-h(c,listed:true)={
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    show heading:set text(size:fs,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:2*fs,sticky:true)
    v(3*fs)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let sig(c)=align(left,{line(length:97%,stroke:.5pt);text(size:fs - 2pt,c)})
  let blank-field(v)=if has(v){v}else{line(length:52%,stroke:.45pt)}
  let blank-inline(v)=if has(v){v}else{[—]}
  {
    set par(first-line-indent:0pt,leading:fs*.6,spacing:fs*.6,justify:false)
    set text(size:fs,top-edge:fs)
    let option-name=if doctor{tr("Kedoktoran","PhD")}else if deg=="master-research"{tr("Sarjana Penyelidikan","Master by Research")}else if deg=="master-mixed"{tr("Sarjana Mod Campuran","Master by Mixed Mode")}else{tr("Kertas Projek","Project Paper")}
    align(right,text(size:9pt,[#tr([Peringkat:],[Programme:]) #option-name]))
    v(10mm)
    align(center,strong[INSTITUTE OF GRADUATE STUDIES / INSTITUT PENGAJIAN SISWAZAH])
    v(.4cm)
    {
      show heading:set align(center)
      show heading:set text(size:fs,weight:"bold")
      heading(level:1,numbering:none,outlined:true,tr([PERAKUAN KEASLIAN PENULISAN],[DECLARATION OF ORIGINAL WORK]))
    }
    v(.5cm)
    [#tr([Tarikh:],[Date:]) #blank-field(if meta.is_blind{""}else{get("declaration_date")})]
    v(.5cm)
    strong(tr([i. Perakuan pelajar],[i. Student’s declaration]))
    v(.25cm)
    if has(s("declaration")) and not meta.is_blind{s("declaration")}else{
      if ms{
        [Saya, #blank-inline(candidate) (No. Matrik #blank-inline(if meta.is_blind{""}else{get("student_id")})#if has(get("faculty")){[, #get("faculty")]}), mengaku bahawa karya bertajuk #meta.title ialah hasil kerja saya sendiri. Semua sumber yang digunakan telah dinyatakan dan diakui dalam teks, dan tiada mana-mana bahagian ditulis untuk saya oleh orang lain.]
      }else{
        [I, #blank-inline(candidate) (Matric No. #blank-inline(if meta.is_blind{""}else{get("student_id")})#if has(get("faculty")){[, #get("faculty")]}), declare that the work entitled #meta.title is my original work. All other sources are explicitly acknowledged, and no part of the work has been written for me by another person.]
      }
    }
    v(1.4cm)
    box(width:42%,sig(tr([Tandatangan pelajar],[Signature of student])))
    v(1.1cm)
    strong(tr([ii. Perakuan penyelia],[ii. Supervisor’s declaration]))
    v(.25cm)
    if ms{
      [Saya, #blank-inline(if meta.is_blind{""}else{get("advisor")}), memperakui bahawa karya bertajuk #meta.title telah disediakan oleh pelajar di atas dan dikemukakan kepada Institut Pengajian Siswazah bagi memenuhi syarat penganugerahan ijazah #degree. Sepanjang pengetahuan saya, karya ini ialah hasil kerja pelajar tersebut.]
    }else{
      [I, #blank-inline(if meta.is_blind{""}else{get("advisor")}), certify that the work entitled #meta.title was prepared by the named student and submitted to the Institute of Graduate Studies for the conferment of #degree. To the best of my knowledge, it is the student’s work.]
    }
    v(1.4cm)
    grid(columns:(1fr,1fr),column-gutter:.8cm,align:left+top,sig(tr([Tarikh],[Date])),sig(tr([Tandatangan penyelia],[Signature of supervisor])))
  }
  next()
  {
    set text(font:latin-sans,size:9pt,top-edge:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,strong[INSTITUT PENGAJIAN SISWAZAH / INSTITUTE OF GRADUATE STUDIES])
    v(4mm)
    {
      show heading:set align(center)
      show heading:set text(size:9pt,weight:"bold")
      heading(level:1,numbering:none,outlined:true,[BORANG PENGESAHAN PENYERAHAN TESIS/DISERTASI/LAPORAN KERTAS PROJEK \
      DECLARATION OF THESIS/DISSERTATION/PROJECT PAPER FORM])
    }
    v(3mm)
    grid(columns:(28mm,1fr),align:left+top,row-gutter:6pt,[Tajuk / Title:],meta.title,[No. Matrik / Matric No.:],blank-field(if meta.is_blind{""}else{get("student_id")}),[Saya / I am:],blank-field(candidate))
    v(5mm)
    [Tesis/Disertasi ini disimpan di Universiti Pendidikan Sultan Idris (Perpustakaan Tuanku Bainun) di bawah syarat berikut. / This thesis or dissertation is retained at Universiti Pendidikan Sultan Idris under the following conditions.]
    v(3mm)
    enum(
      [Karya ini adalah hak milik Universiti Pendidikan Sultan Idris. / The work is the property of Universiti Pendidikan Sultan Idris.],
      [Perpustakaan boleh membuat salinan untuk tujuan rujukan dan pendidikan. / The library may make copies for reference and education.],
      [Perpustakaan boleh membuat salinan untuk pertukaran akademik. / The library may make copies for academic exchange.],
      [Sila pilih kategori. / Select a category.],
    )
    v(4pt)
    let access=get("access",d:"unselected")
    let tick(k)=if access==k{[X]}else{[]}
    table(
      columns:(12mm,35mm,1fr),align:(center+top,center+top,left+top),inset:(x:4pt,top:4pt,bottom:6pt),stroke:.5pt,
      table.header([✓],[Kategori / Category],[Syarat / Conditions]),
      tick("open"),[AKSES TERBUKA / OPEN ACCESS],[Dibenarkan diterbitkan secara fizikal atau akses terbuka dalam talian. / Physical or open online publication permitted.],
      tick("limited"),[TERHAD / LIMITED],[Akses disekat mengikut tempoh yang ditentukan oleh organisasi. / Access restricted for the period specified by the relevant organization.],
      tick("confidential"),[SULIT / CONFIDENTIAL],[Maklumat sulit di bawah Akta Rahsia Rasmi 1972. / Confidential information under the Official Secrets Act 1972.],
      tick("embargo"),[EMBARGO],[Embargo selama dua tahun. / Two-year embargo.],
    )
    if not meta.is_blind and has(get("access_reason")){[Sebab / Reason: #get("access_reason")]}
    v(2mm)
    [Nota / Note: Jika tiada pilihan ditandakan, akses terbuka digunakan. Lampirkan surat yang diperlukan untuk TERHAD atau SULIT. / Open access applies if no choice is marked. Attach the required authority’s letter for limited or confidential access.]
    v(10mm)
    grid(columns:(1fr,1fr),align:left+top,column-gutter:8mm,sig([Tandatangan Pelajar / Student’s signature]),sig([Tandatangan Penyelia / Supervisor’s signature and official stamp]))
    v(5mm)
    [Tarikh / Date: #if not meta.is_blind{get("declaration_date")}]
  }
  next()
  if not meta.is_blind and has(s("acknowledgements")){
    front-h(tr([PENGHARGAAN],[ACKNOWLEDGEMENT]))
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
    s("acknowledgements")
    next()
  }
  let abstract(c,malay)=if has(c){
    set text(lang:if malay{"ms"}else{"en"},region:"MY")
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
    if (malay!=ms) and has(get("translated_title")){
      v(3*fs)
      block(width:100%,sticky:true,align(center,strong(upper(get("translated_title")))))
      v(2*fs)
      show heading:set block(above:0pt,below:2*fs,sticky:true)
      show heading:set align(center)
      show heading:set text(size:fs,weight:"bold")
      heading(level:1,numbering:none,if malay{[ABSTRAK]}else{[ABSTRACT]})
    }else{front-h(if malay{[ABSTRAK]}else{[ABSTRACT]})}
    c
    if not malay and not ms and has(s("abstract")) and has(s("abstract-en")){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([Abstrak bahasa Inggeris sudah menggunakan medan Abstrak utama. Gabungkan kedua-dua teks.],[The English abstract already uses the primary Abstract field. Combine both texts into one abstract.])))}
    next()
  }
  abstract(if ms{s("abstract")}else{s("abstract-ms")},true)
  abstract(if ms or not has(s("abstract")){s("abstract-en")}else{s("abstract")},false)
  let outline-style(e,gap)=link(e.element.location(),block(width:100%,above:0pt,below:gap,inset:(left:(e.level - 1)*8mm),{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    let title=if e.element.func()==heading and e.element.body==bare-app{[]}else if e.element.func()==heading and e.body() in ([PERAKUAN KEASLIAN PENULISAN],[DECLARATION OF ORIGINAL WORK]){tr([PERAKUAN],[RECOGNITION])}
    else if e.element.func()==heading and e.body().at("children",default:()).len()>0 and e.element.body==[BORANG PENGESAHAN PENYERAHAN TESIS/DISERTASI/LAPORAN KERTAS PROJEK \
      DECLARATION OF THESIS/DISSERTATION/PROJECT PAPER FORM]{tr([PENGESAHAN PENYERAHAN],[DECLARATION])}
    else if e.element.func()==heading and e.level==1 and e.element.numbering!=none{strong(upper(e.body()))}
    else{e.body()}
    grid(columns:(1fr,auto),column-gutter:8pt,align:(left+top,right+top),[#e.prefix() #title],e.page())
  }))
  front-h(tr([KANDUNGAN],[CONTENTS]))
  {
    set par(first-line-indent:0pt,leading:double,spacing:double,justify:false)
    align(right,strong(tr([Muka Surat],[Page])))
    v(double)
    show outline.entry:e=>outline-style(e,double)
    outline(title:none,depth:4)
  }
  next()
  let listing(label,target,tag,gap)=context if query(target).len()>0{
    front-h(label)
    set par(first-line-indent:0pt,leading:single,spacing:gap,justify:false)
    grid(columns:(1fr,auto),align:(left,right),strong(tag),strong(tr([Muka Surat],[Page])))
    v(if gap==double{3*(fs+single) - fs}else{2*(fs+single) - fs})
    show outline.entry:e=>outline-style(e,gap)
    outline(title:none,target:target)
    next()
  }
  listing(tr([SENARAI JADUAL],[LIST OF TABLES]),figure.where(kind:table),tr([No. Jadual],[Table No.]),double)
  listing(tr([SENARAI RAJAH],[LIST OF FIGURES]),figure.where(kind:image),tr([No. Rajah],[No. Figures]),single)
  if has(s("abbreviations")) or has(s("symbols")){
    front-h(tr([SENARAI SINGKATAN],[LIST OF ABBREVIATIONS]))
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    if has(s("abbreviations")){s("abbreviations")}
    if has(s("abbreviations")) and has(s("symbols")){parbreak()}
    if has(s("symbols")){s("symbols")}
    next()
  }
  let appendix-marker=metadata("upsi-appendix-heading")
  context if has(s("appendix")){
    front-h(tr([SENARAI LAMPIRAN],[LIST OF APPENDIXES]))
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    for (i,m) in query(metadata.where(value:"upsi-appendix-heading")).enumerate(){
      let h=query(heading.where(level:1).after(m.location())).first()
      link(h.location(),block(width:100%,[#numbering("A",i+1) #if h.body!=bare-app{h.body}]))
    }
    next()
  }
  let chapter-marker=metadata("upsi-chapter-start")
  let chapter-page()=query(metadata.where(value:"upsi-chapter-start")).any(m=>m.location().page()==here().page())
  set page(numbering:"1",number-align:top+right,footer:[],header:context if not chapter-page(){
    let first=query(metadata.where(value:"upsi-body-start")).any(m=>m.location().page()==here().page())
    align(right,text(size:fs,if first{[1]}else{counter(page).display("1")}))
  },header-ascent:24pt)
  counter(page).update(1)
  metadata("upsi-body-start")
  counter(heading).update(0)
  set heading(numbering:(..ns)=>if ns.pos().len()==1{[#chapter #ns.pos().first()]}else{numbering("1.1",..ns.pos())},supplement:tr([Bahagian],[Section]))
  show heading.where(level:1):set heading(supplement:none)
  show heading:set text(size:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:double,spacing:double,justify:false)
  show heading:set block(above:pitch,below:single,sticky:true)
  show heading.where(level:1):set block(above:0pt,below:0pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{
      v(1in)
      align(center,context counter(heading).display(h.numbering))
      v(4*fs)
      align(center,upper(h.body))
      v(4*fs)
    }else{align(center,h.body)}
  }
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:single)
  show figure.where(kind:table):set figure(supplement:tr([Jadual],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Rajah],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,above:0pt,below:single,{
    set text(size:fs)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(left,{
      if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering)]);linebreak()}
      emph(c.body)
    })
  })
  show figure:set block(above:pitch,below:pitch)
  set table(align:left+top)
  show table.cell:set text(size:fs - 1pt)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set text(size:fs - 2pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:tr([Persamaan],[Equation]))
  let sections(b)={
    let out=()
    let h=none
    let pre=()
    let rest=()
    let blank(e)=e in ([],[ ]) or e.func()==parbreak
    for x in b.at("children",default:(b,)){
      if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
        let last=rest.enumerate().filter(q=>not blank(q.last())).last(default:none)
        let markers=if last!=none and last.last().func()==(context []).func(){rest.slice(last.first())}else{()}
        if markers.len()>0{rest=rest.slice(0,last.first())}
        if h!=none or rest.any(x=>not blank(x)){out.push((h,pre,rest))}
        h=x
        pre=markers
        rest=()
      }else{rest.push(x)}
    }
    if h!=none or rest.len()>0{out.push((h,pre,rest))}
    out
  }
  let reset()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
  }
  if has(s("body")){
    for (i,(h,pre,body)) in sections(s("body")).enumerate(){
      if h!=none{
        if i>0{next()}
        chapter-marker
        reset()
        pre.join()
        h
      }
      if h!=none{
        let first=body.position(x=>x not in ([],[ ]) and x.func()!=parbreak)
        if first!=none and body.at(first).func()!=heading{
          let end=body.slice(first).position(x=>x.func()==parbreak)
          let stop=if end==none{body.len()}else{first+end}
          {set par(first-line-indent:0pt);body.slice(0,stop).join()}
          body.slice(stop).join()
        }else{body.join()}
      }else{body.join()}
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    front-h(tr([RUJUKAN],[REFERENCE]))
    render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:double,hanging-indent:.5in)
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#app #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:app)
    show heading.where(level:1):set block(above:0pt,below:single,sticky:true)
    show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,context [#counter(heading).display(h.numbering) #if h.body!=bare-app{h.body}]))
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    let parts=sections(s("appendix"))
    for (i,(h,pre,b)) in parts.enumerate(){
      if i>0{next()}
      reset()
      counter(page).update(1)
      set page(numbering:(..ns)=>[#numbering("A",i+1)#ns.pos().first()],number-align:top+right,footer:[],header:context align(right,[#numbering("A",i+1)#counter(page).display("1")]))
      appendix-marker
      pre.join()
      if h!=none{h}else{heading(level:1,bare-app) }
      b.join()
    }
  }
}
