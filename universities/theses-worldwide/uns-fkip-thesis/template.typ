#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none,"",[],[ ])
  let kind = g("degree_type",d:"Skripsi")
  let ug = kind=="Skripsi"
  let phd = kind=="Disertasi"
  let degree = if ug{"Tugas Akhir"}else{kind}
  let level = if ug{"Sarjana Pendidikan"}else if phd{"Doktor"}else{"Magister"}
  let program = g("program")
  let faculty = "Fakultas Keguruan dan Ilmu Pendidikan"
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).join(", ")}else{""}
  let lines(x) = if has(x){x.split("\n").filter(has)}else{()}
  let advisors = if named{lines(g("advisor"))}else{()}
  let ids = if named{lines(g("advisor_id"))}else{()}
  let panel = if named{lines(g("committee"))}else{()}
  let ch-num = g("figure_numbering",d:"Sequential")=="By chapter"
  let chapter = state("uns-chapter","")
  let append = state("uns-append",false)
  let next() = pagebreak(weak:true)
  let marker(m) = query(metadata.where(value:m)).first(default:none)
  let main-page() = {
    let b=marker("uns-body")
    b!=none and here().page()>=b.location().page()
  }
  let main-folio() = str(here().page() - marker("uns-body").location().page() + 1)
  let chapter-page() = query(heading.where(level:1)).any(h=>h.location().page()==here().page() and h.numbering!=none and h.supplement==[Bab])
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  let body-font = if phd and g("font_choice")=="sans"{latin-sans}else{latin-serif}
  set text(font:body-font,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(width:215mm,height:280mm,margin:(left:4cm,right:3cm,top:4cm,bottom:3cm),numbering:"i",header-ascent:1cm,footer-descent:1cm - 12pt,
    header:context{
      if main-page() and not chapter-page(){align(right,main-folio())}
    },footer:context{
      if main-page(){
        if chapter-page(){align(center,move(dx:-5mm,main-folio()))}
      }else if here().page()>1 or kind=="Tesis"{align(center,move(dx:-5mm,counter(page).display("i")))}
    })
  set par(leading:8.7pt,spacing:8.7pt,justify:true,first-line-indent:(amount:1.5cm,all:true))
  let single(c) = {
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    c
  }
  let ctr(c,size:12pt,bold:false)=block(width:100%,{
    set par(leading:size*.15,spacing:size*.15,first-line-indent:0pt,justify:false)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      show image:set image(height:if ug{3cm}else{4cm},width:if ug{3cm}else{4cm},fit:"contain")
      align(center,s("cover-logo"))
    }
  }
  let group(show-program:true)=ctr([
    #if show-program and has(program){[#upper("Program Studi "+program)#linebreak()]}
    #upper(faculty)#linebreak()UNIVERSITAS SEBELAS MARET#linebreak()SURAKARTA#linebreak()#g("date")
  ],bold:true)
  let hide-label(c) = {
    show heading:_=>[]
    heading(level:1,numbering:none,outlined:true,c)
  }
  hide-label(if ug{[HALAMAN JUDUL]}else{[JUDUL]})
  single({
    ctr(upper(meta.title),size:14pt,bold:true)
    v(1fr)
    if ug{logo();v(1fr)}
    ctr(upper(degree),bold:true)
    if not ug{
      v(6pt)
      ctr([Disusun untuk Memenuhi Sebagian Persyaratan Mencapai Derajat #level#linebreak()Program Studi #program])
      v(1fr)
      logo()
    }
    v(1fr)
    if named{ctr([Oleh:#linebreak()#upper(names)#linebreak()#g("student_id")],bold:true)}
    v(1fr)
    group(show-program:ug)
  })
  next()
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  let front(c,outlined:true)={
    show heading:set align(center)
    show heading:set block(above:0pt,below:8.7pt,sticky:true)
    heading(level:1,numbering:none,outlined:outlined,c)
  }
  let field(label,value)= (label,[:],value)
  let identity()=single(grid(columns:(auto,auto,1fr),column-gutter:5pt,row-gutter:4pt,align:left+top,
    ..field([Nama],names),..field([NIM],g("student_id")),..field([Program Studi],program)))
  let sig(role,n,id)=block(width:100%,{
    single({
      role
      v(15mm)
      if has(n){n}else{line(length:80%)}
      if has(id){linebreak();[NIP #id]}
    })
  })
  if named{
    front(if ug{[PERNYATAAN KEASLIAN TULISAN]}else if phd{[PERNYATAAN ORISINALITAS DAN PUBLIKASI]}else{[PERNYATAAN KEASLIAN TESIS]})
    identity()
    v(12pt)
    s("originality")
    v(12pt)
    align(right,block(width:55%,single({
      [Surakarta, #g("approval_date")#linebreak()Yang membuat pernyataan,]
      v(17mm)
      [Meterai dan tanda tangan]
      v(9mm)
      [#names#linebreak()#g("student_id")]
    })))
    next()
    if ug{
      front([PENGAJUAN TUGAS AKHIR])
      single({
        ctr(upper(meta.title),size:14pt,bold:true)
        v(1fr)
        ctr([Oleh:#linebreak()#upper(names)#linebreak()#g("student_id")],bold:true)
        v(1fr)
        ctr([Tugas Akhir#linebreak()Diajukan untuk memenuhi salah satu persyaratan mendapatkan gelar#linebreak()Sarjana Pendidikan Program Studi #program],bold:true)
        v(1fr)
        group(show-program:false)
      })
      next()
    }
    if ug {front([PERSETUJUAN]);identity();single(grid(columns:(auto,auto,1fr),column-gutter:5pt,align:left+top,..field([Judul Tugas Akhir],meta.title)))}
    else{
      hide-label([PERSETUJUAN PEMBIMBING])
      ctr(upper(meta.title),size:14pt,bold:true);v(12pt)
      ctr(upper(degree),bold:true);v(12pt)
      ctr([Oleh:#linebreak()#names#linebreak()NIM #g("student_id")],bold:true)
    }
    v(14pt)
    single({
      if ug{
        [Tugas Akhir ini telah disetujui untuk dipertahankan di hadapan Tim Penguji Tugas Akhir Fakultas Keguruan dan Ilmu Pendidikan Universitas Sebelas Maret Surakarta.]
        v(8mm)
        align(right,[Surakarta, #g("approval_date")])
        v(5mm)
        ctr([Persetujuan Pembimbing])
        v(8mm)
        grid(columns:(1fr,1fr),align:left+top,column-gutter:10mm,
          sig([Pembimbing I],advisors.at(0,default:""),ids.at(0,default:"")),
          sig([Pembimbing II],advisors.at(1,default:""),ids.at(1,default:"")))
      }else{
        let roles=if phd{("Promotor","Kopromotor I","Kopromotor II")}else{("Pembimbing","Kopembimbing")}
        grid(columns:(28mm,1fr,21mm,18mm),align:left+top,column-gutter:3pt,row-gutter:8pt,
          [Komisi Pembimbing],[Nama],[Tanda Tangan],[Tanggal],
          ..roles.enumerate().map(((i,r))=>(r,[#advisors.at(i,default:"")#if has(ids.at(i,default:"")){[ #linebreak()NIP #ids.at(i)]}],line(length:100%),line(length:100%))).flatten())
        v(14pt)
        ctr([Telah dinyatakan memenuhi syarat#linebreak()pada tanggal #g("approval_date")],bold:true)
        v(10pt)
        align(center,block(width:90%,sig([Kepala Program Studi #program#linebreak()#faculty#linebreak()Universitas Sebelas Maret],g("program_head"),g("head_id"))))
      }
      s("advisor-approval")
    })
    next()
    if ug{
      front([PENGESAHAN TUGAS AKHIR])
      identity()
      single(grid(columns:(auto,auto,1fr),column-gutter:5pt,align:left+top,..field([Judul Tugas Akhir],meta.title)))
    }else{
      hide-label([PENGESAHAN PENGUJI])
      ctr(upper(meta.title),size:14pt,bold:true);v(10pt)
      ctr(upper(degree),bold:true)
      ctr([Oleh:#linebreak()#names#linebreak()#g("student_id")],bold:true)
    }
    v(10pt)
    single({
      let roles=if phd{("Ketua","Sekretaris","Anggota","Anggota","Anggota","Anggota","Anggota","Anggota","Anggota")}else{("Ketua","Sekretaris","Anggota I","Anggota II")}
      let n=if phd{if g("defense_stage")=="Ujian Terbuka"{9}else{8}}else{4}
      ctr([Tim Penguji],bold:true)
      v(6pt)
      grid(columns:(25mm,1fr,22mm,18mm),align:left+top,column-gutter:3pt,row-gutter:6pt,
        [Jabatan],[Nama],[Tanda Tangan],[Tanggal],
        ..roles.slice(0,n).enumerate().map(((i,r))=>(r,panel.at(i,default:""),line(length:100%),line(length:100%))).flatten())
      v(10pt)
      ctr([Telah dipertahankan di depan penguji#if phd{[ pada #g("defense_stage")]}#linebreak()Dinyatakan telah memenuhi syarat#linebreak()pada tanggal #g("defense_date")],bold:true)
      v(8mm)
      grid(columns:(1fr,1fr),align:left+top,column-gutter:10mm,
        sig([Dekan FKIP UNS],g("dean"),g("dean_id")),
        sig([Kepala Program Studi #program],g("program_head"),g("head_id")))
      s("approval")
    })
    next()
  }
  let abstract-page(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      let title=if en and has(g("title_en")){g("title_en")}else{meta.title}
      if ug{front(if en{[ABSTRACT]}else{[ABSTRAK]})}
      else{hide-label(if en{[ABSTRACT]}else{[ABSTRAK]})}
      {
        set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:true)
        if named{
          [#if has(names){[#names. ]}#if has(g("student_id")){[#g("student_id"). ]}#if advisors.len()>0{[#if en{[Supervisor:]}else{[Pembimbing:]} #advisors.join("; "). ]}#strong(if ug{upper(title)}else{emph(title)}). #(degree,faculty,"Universitas Sebelas Maret").filter(has).join(", ").#if has(g("date")){[ #g("date").]}]
          parbreak()
        }
        if not ug{ctr(if en{[ABSTRACT]}else{[ABSTRAK]},bold:true)}
        a
        parbreak()
        let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
        if keys.len()>0{[#strong(if en{[Keywords:]}else{[Kata kunci:]}) #keys.join(", ")]}
      }
      next()
    }
  }
  let optional(k,title)={
    if has(s(k)){front(title);s(k);next()}
  }
  if phd{optional("motto",[MOTTO]);if named{optional("dedication",[PERSEMBAHAN])}}
  abstract-page()
  abstract-page(en:true)
  if not phd{optional("motto",[MOTTO]);if named{optional("dedication",[PERSEMBAHAN])}}
  if named and has(s("acknowledgements")){
    front([PRAKATA])
    s("acknowledgements")
    v(8pt)
    align(right,[Surakarta, #g("date")#linebreak()Penulis])
    next()
  }
  context if query(heading.where(outlined:true)).len()>1{
    front([DAFTAR ISI])
    align(right,[Halaman])
    single({
      show outline.entry:it=>{
        let e=it.element
        let prefix=if e.numbering==none{[]}else if it.level==1 and e.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(e.location()).first()) ]}else{[#it.prefix() ]}
        block(width:100%,above:0pt,below:4pt,link(e.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:4pt,[#h((it.level - 1)*6mm)#prefix#if it.level==1 and e.numbering!=none and e.supplement==[Bab]{upper(it.body())}else{it.body()} #box(width:1fr,repeat[.])],it.page())))
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listof(title,label,t)=context if query(t).len()>0{
    front(title)
    grid(columns:(1fr,auto),align:(left,right),label,[Halaman])
    single(outline(title:none,target:t))
    next()
  }
  listof([DAFTAR TABEL],[Tabel],figure.where(kind:table,outlined:true))
  listof([DAFTAR GAMBAR],[Gambar],figure.where(kind:image,outlined:true))
  context if query(heading.where(supplement:[Lampiran])).len()>0{
    front([DAFTAR LAMPIRAN])
    single(outline(title:none,target:heading.where(supplement:[Lampiran]),depth:1))
    next()
  }
  optional("symbols",[DAFTAR ISTILAH])
  set page(numbering:"1")
  counter(page).update(1)
  metadata("uns-body")
  counter(heading).update(0)
  let reset-floats()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  reset-floats()
  let fnum(n)=if (ch-num or append.get()) and chapter.get()!=""{[#chapter.get().#n]}else{str(n)}
  set figure(numbering:n=>fnum(n),gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:if phd{bottom}else{top})
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:c=>context block(width:100%,sticky:c.position==top,align(left,if ug{[#strong(c.supplement + [ ] + c.counter.display(c.numbering))#linebreak()#emph(c.body)]}else{c}))
  show figure:set align(center)
  show figure:set block(above:if phd{18pt}else{12pt},below:if phd{18pt}else{12pt})
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set table(align:left+top)
  show table.cell:c=>block(width:100%,inset:2pt,c.body)
  set math.equation(numbering:n=>[(#fnum(n))],supplement:[Persamaan])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt)
  {
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      let last=n.last()
      if n.len()==1{[BAB #numbering("I",last)#linebreak()]}else if n.len()==2{numbering("A.",last)}else if n.len()==3{numbering("1.",last)}else if n.len()==4{numbering("a.",last)}else{numbering("1)",last)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:8.7pt,sticky:true)
    show heading.where(level:1):h=>{
      next()
      chapter.update(str(counter(heading).at(h.location()).first()))
      if ch-num{reset-floats()}
      upper(h)
    }
    show heading.where(level:2):set align(center)
    s("body")
  }
  if has(s("bibliography")){
    next()
    front(if ug{[DAFTAR RUJUKAN]}else{[DAFTAR PUSTAKA]})
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:1.5cm,entry-spacing:8.7pt)
  }
  if has(s("appendix")){
    next()
    append.update(true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1.",ns.pos().last())]}else{numbering("1.",ns.pos().last())},supplement:[Lampiran])
    show heading.where(level:1):h=>{
      next()
      chapter.update(numbering("A",counter(heading).at(h.location()).first()))
      reset-floats()
      h
    }
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if ns.any(top){
      let i=ns.position(top)
      let prefix=ns.slice(0,i)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      ns.at(i)
      prefix.join()
      ns.slice(i+1).join()
    }else{heading(level:1)[Data tambahan];a}
  }
}
