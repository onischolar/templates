#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let level=g("degree_type",d:"S1")
  let doctoral=level.starts-with("S3")
  let masters=level.starts-with("S2")
  let work=if has(g("work_type")){g("work_type")}else if doctoral{"Disertasi"}else if masters{"Tesis"}else if level=="D4"{"Tugas Akhir"}else{"Skripsi"}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let faculty=g("faculty")
  let program=g("program")
  let year=g("year")
  let lines(c)=if has(c){c.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let advisor-ids=if named{lines(g("advisor_id"))}else{()}
  let committee=if named{lines(g("committee"))}else{()}
  let committee-ids=if named{lines(g("committee_ids"))}else{()}
  let next()=pagebreak(weak:true)
  let marker(k)=query(metadata.where(value:k)).first(default:none)
  let mp(k)=if marker(k)!=none{marker(k).location().page()}else{0}
  let main()=mp("unesa-main")>0 and here().page()>=mp("unesa-main")
  let print-mode=g("printing")=="print"
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:("Book Antiqua",)+latin-serif,size:10pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  let body-spacing=11.5pt*1.15 - 10pt
  let one=1.5pt
  set par(leading:body-spacing,spacing:body-spacing,justify:true,first-line-indent:(amount:10mm,all:true))
  set page(paper:"a5",margin:(inside:2.5cm,outside:2cm,top:2.5cm,bottom:2cm),numbering:"i",header:none,footer-descent:8mm - 10pt,
    footer:context{
      if main(){
        align(center,str(here().page() - mp("unesa-main") + 1))
      }else if mp("unesa-inner")>0 and here().page()>=mp("unesa-inner"){
        align(center,numbering("i",here().page() - mp("unesa-inner") + 1))
      }
    })
  let compact(c)={
    set par(leading:one,spacing:one,first-line-indent:0pt,justify:false)
    c
  }
  let ctr(c,bold:false,size:10pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let invisible(c)={
    show heading:_=>[]
    heading(level:1,numbering:none,outlined:true,c)
  }
  let logo()=if has(s("cover-logo")){
    show figure:set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    show image:set image(width:55mm,height:55mm,fit:"contain")
    align(center,s("cover-logo"))
  }else{v(55mm)}
  let cover()=compact({
    ctr(upper(meta.title),bold:true)
    v(1fr)
    ctr(emph([LAPORAN TUGAS AKHIR]),bold:true)
    v(1fr)
    logo()
    v(1fr)
    if named{ctr([Oleh#linebreak()#upper(names)#linebreak()NIM #id],bold:true)}
    v(1fr)
    ctr([UNIVERSITAS NEGERI SURABAYA#linebreak()#upper(faculty)#linebreak()#emph(upper("PROGRAM STUDI "+program))#linebreak()#year],bold:true)
  })
  if print-mode{cover();pagebreak();v(1fr);pagebreak()}
  counter(page).update(1)
  metadata("unesa-inner")
  invisible([SAMPUL DALAM])
  cover()
  next()
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:body-spacing,spacing:body-spacing,justify:false)
  show heading:set block(above:body-spacing,below:body-spacing,sticky:true)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if en{[ABSTRACT]}else{[ABSTRAK]})
      {
        set par(leading:one,spacing:one,first-line-indent:0pt,justify:true)
        if named{
          [#if has(names){[#names. ]}#emph(if en and has(g("title_en")){g("title_en")}else{meta.title}). #work. Surabaya#if has(faculty) or has(year){[: #(faculty,year).filter(has).join(", ")]}.]
          parbreak()
        }
        a
        parbreak()
        let k=if en{meta.keywords_en_list}else{meta.keywords_list}
        if k.len()>0{[#strong(if en{[Keywords:]}else{[Kata kunci:]}) #k.join(", ")]}
      }
      next()
    }
  }
  summary()
  summary(en:true)
  let field(k,v)=(k,[:],v)
  let info(full:true)=grid(columns:(29mm,3mm,1fr),align:left+top,row-gutter:3pt,
    ..field([Nama Mahasiswa],names),..field([NIM],id),..(if full{field([Program Studi],program)+field([Jenjang],level)+field([Fakultas],faculty)}else{()}),..field([Judul Penelitian],meta.title))
  let sig(role,n,i,space:17mm,id-label:"NIP")=block(width:100%,compact({
    role
    v(space)
    if has(n){n}else{line(length:80%)}
    if has(i){linebreak();[#id-label #i]}
  }))
  if named{
    front([SURAT PERNYATAAN ORISINALITAS LAPORAN TUGAS AKHIR])
    compact({
      [Saya yang bertanda tangan di bawah ini:]
      v(4pt)
      info()
      v(5pt)
      if has(s("originality")){s("originality")}else{
        [Laporan tugas akhir ini merupakan karya sendiri, disusun dengan menjunjung etika akademik dan tanpa plagiasi.]
        parbreak()
        [1. Karya ini tidak berasal dari penjiplakan karya pihak lain.]
        parbreak()
        [2. Karya ini belum pernah diajukan untuk memperoleh gelar di perguruan tinggi lain.]
        parbreak()
        [3. Semua sumber dan kutipan dicantumkan sesuai ketentuan akademik.]
        parbreak()
        [4. Apabila karya disusun berdasarkan artikel yang diterbitkan, kepengarangan dan kontribusinya dinyatakan secara benar.]
        parbreak()
        [5. Pelanggaran integritas akademik, termasuk penyalahgunaan AI, tunduk pada sanksi yang berlaku.]
      }
      v(8mm)
      sig([Surabaya, #g("approval_date")#linebreak()Yang Membuat Pernyataan,#linebreak()Materai Rp 10.000],names,id,space:12mm,id-label:"NIM")
    })
    next()
    front([FORM PERNYATAAN PENGGUNAAN ARTIFICIAL INTELLIGENCE (AI) DALAM KARYA AKADEMIK])
    compact({
      info()
      v(5pt)
      [Dengan ini menyatakan bahwa:]
      v(3pt)
      let ai=g("ai_use")
      [1. #if ai=="used"{[Saya menggunakan bantuan AI dalam penyusunan karya akademik ini.]}else if ai=="not-used"{[Saya tidak menggunakan bantuan AI dalam penyusunan karya akademik ini.]}else{[Penggunaan AI: ................. (isi sesuai keadaan sebenarnya).]}]
      parbreak()
      [2. Bentuk pemanfaatan AI (jika digunakan):]
      let purposes=lines(g("ai_purposes"))
      let check(k,c)=grid(columns:(10pt,1fr),align:left+top,column-gutter:2pt,
        box(rect(width:8pt,height:8pt,stroke:.5pt,inset:0pt,align(center+horizon,if ai=="used" and g("ai_"+k)=="yes"{text(size:7pt)[×]}else{[]}))),c)
      check("ideas",[Eksplorasi ide atau gagasan])
      check("outline",[Perumusan kerangka tulisan])
      check("language",[Pengecekan tata bahasa atau penyuntingan])
      check("analysis",[Analisis data atau simulasi])
      check("illustration",[Pembuatan ilustrasi atau diagram])
      if ai=="used" and purposes.len()>0{[Lainnya: #purposes.join("; ")]}else if ai=="not-used"{[Lainnya: Tidak ada.]}else{[Lainnya: ......................]}
      parbreak()
      [3. Isi, argumentasi dan kesimpulan merupakan hasil pemikiran sendiri, bukan sekadar salinan keluaran AI.]
      parbreak()
      [4. Saya bertanggung jawab atas keaslian, keabsahan dan integritas akademik karya ini.]
      parbreak()
      [5. Pelanggaran ketentuan ini dapat dikenai sanksi akademik sesuai peraturan universitas.]
      if has(s("ai-declaration")){parbreak();s("ai-declaration")}
      v(7mm)
      align(right,block(width:58%,sig([Surabaya, #g("approval_date")#linebreak()Yang Membuat Pernyataan,],names,id,space:15mm,id-label:"NIM")))
    })
    next()
    front([HALAMAN PERSETUJUAN LAPORAN TUGAS AKHIR])
    ctr([BENTUK: #upper(work)],bold:true)
    compact({
      v(7mm)
      info(full:false)
      v(5mm)
      [ini telah disetujui dan dinyatakan memenuhi syarat untuk diajukan dalam ujian tugas akhir.]
      v(14mm)
      [Surabaya, #g("approval_date")]
      v(5pt)
      grid(columns:(1fr,1fr),align:left+top,column-gutter:8mm,
        sig(if doctoral{[Promotor]}else{[Pembimbing I]},advisors.at(0,default:""),advisor-ids.at(0,default:"")),
        sig(if doctoral{[Kopromotor]}else{[Pembimbing II]},advisors.at(1,default:""),advisor-ids.at(1,default:"")))
      s("advisor-approval")
    })
    next()
    front([HALAMAN PENGESAHAN TUGAS AKHIR])
    ctr([BENTUK: #upper(work)],bold:true)
    compact({
      v(5mm)
      info(full:false)
      v(4mm)
      [ini telah dipertahankan di hadapan dewan penguji pada tanggal #g("defense_date").]
      v(5mm)
      let row(i)=([#committee.at(i,default:"")#linebreak()NIP #committee-ids.at(i,default:"")],box(line(length:17mm,stroke:.4pt)),box(line(length:18mm,stroke:.4pt)))
      grid(columns:(1fr,24mm,30mm),align:(left+top,center+top,center+top),row-gutter:3mm,column-gutter:3mm,[Dewan Penguji],[Tanda Tangan],[Tanggal Selesai/Revisi],..range(calc.max(committee.len(),if doctoral{5}else{3})).map(row).flatten())
      v(4mm)
      grid(columns:(1fr,1fr),align:left+top,column-gutter:8mm,
        sig([Mengesahkan,#linebreak()Dekan/Direktur #faculty],g("dean"),g("dean_id"),space:10mm),
        sig([Mengetahui,#linebreak()Koordinator Program Studi],g("program_head"),g("head_id"),space:10mm))
      s("approval")
    })
    next()
  }
  if named and has(s("dedication")){
    front([PERSEMBAHAN])
    text(size:11pt,s("dedication"))
    next()
  }
  if has(s("motto")){front([MOTO]);s("motto");next()}
  if named and has(s("acknowledgements")){
    front([KATA PENGANTAR])
    {
      set par(leading:7.25pt,spacing:7.25pt)
      s("acknowledgements")
    }
    v(5mm)
    align(right,[Surabaya, #year#linebreak()Penulis])
    next()
  }
  context if query(heading.where(outlined:true)).len()>1{
    front([DAFTAR ISI])
    compact({
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:one,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listing(label,target)=context if query(target).len()>0{
    front(label)
    compact(outline(title:none,target:target))
    next()
  }
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  if has(s("symbols")){front([DAFTAR ISTILAH]);s("symbols");next()}
  set page(numbering:"1")
  counter(page).update(1)
  metadata("unesa-main")
  counter(heading).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(figure.where(kind:table)).update(0)
  counter(math.equation).update(0)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:one,spacing:one,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  show figure:set block(above:body-spacing,below:body-spacing)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt,justify:false)
  show table.cell:c=>block(width:100%,inset:1.5pt,c.body)
  set math.equation(numbering:"(1)",supplement:[Persamaan])
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:1.2pt,spacing:1.2pt,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:one,spacing:one)
  {
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{numbering("1.1.1",..n)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:body-spacing,sticky:true)
    show heading.where(level:1):h=>{next();upper(h)}
    s("body")
  }
  if has(s("bibliography")){
    next()
    front([DAFTAR PUSTAKA])
    render-bib(s("bibliography"),size:10pt,leading:one,hanging-indent:8mm,entry-spacing:body-spacing)
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>[A.#n])
    set math.equation(numbering:n=>[(A.#n)])
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1.",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{next();h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){
      let i=children.position(top)
      let prefix=children.slice(0,i)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      children.at(i)
      prefix.join()
      children.slice(i+1).join()
    }else{heading(level:1)[Data tambahan];a}
  }
}
