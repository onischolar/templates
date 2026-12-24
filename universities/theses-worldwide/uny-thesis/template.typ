#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:[])
  let present(x) = x not in (none,"",[],[ ])
  let degree = get("degree_type",default:"Skripsi")
  let doctoral = degree=="Disertasi"
  let masters = degree=="Tesis"
  let undergraduate = not doctoral and not masters
  let type-name = if masters or doctoral {degree} else if degree=="TABS" {"Tugas Akhir Bukan Skripsi"} else if degree=="TAKSO" {"Tugas Akhir Karya Seni/Olahraga"} else {"Tugas Akhir Skripsi"}
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).join(", ")} else {""}
  let student-id = if named {get("student_id")} else {""}
  let program = get("program")
  let faculty = get("faculty")
  let year = get("year")
  let actual-degree = get("degree_name",default:if doctoral{"Doktor"}else if masters{"Magister"}else{"Sarjana"})
  let rows(x) = if present(x){x.split("\n").filter(present)}else{()}
  let advisors = if named {rows(get("advisor"))}else{()}
  let advisor-ids = if named {rows(get("advisor_id"))}else{()}
  let committee = if named {rows(get("committee"))}else{()}
  let print-cover = get("printing")=="print"
  let body-leading = 15.6pt
  let single-leading = 1.8pt
  let next() = pagebreak(weak:true)
  let mark(k) = query(metadata.where(value:k)).first(default:none)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"id",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:body-leading,spacing:body-leading,first-line-indent:(amount:10mm,all:true),justify:true)
  set page(paper:"a4",margin:(left:4cm,right:3cm,top:4cm,bottom:3cm),
    numbering:"i",header:none,footer-descent:body-leading - 1pt,
    footer:context {
      let inner = mark("uny-inner")
      let main = mark("uny-main")
      if main!=none and here().page()>=main.location().page(){
        align(center,move(dx:-5mm,str(here().page()-main.location().page()+1)))
      }else if inner!=none and here().page()>=inner.location().page(){
        align(center,move(dx:-5mm,numbering("i",here().page()-inner.location().page()+1)))
      }
    })
  let compact(c) = {
    set par(leading:single-leading,spacing:single-leading,first-line-indent:0pt,justify:false)
    c
  }
  let centered(c,bold:false) = block(width:100%,align(center,compact(text(weight:if bold{"bold"}else{"regular"},c))))
  let invisible-title(c) = {
    show heading:_=>[]
    heading(level:1,numbering:none,outlined:true,c)
  }
  let logo(k,width) = {
    if present(slot(k)){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:width,height:width,fit:"contain")
      align(center,slot(k))
    }
  }
  let lower-block() = centered([
    #if doctoral and present(program){[#upper("PROGRAM STUDI "+program)#linebreak()]}
    #upper(faculty)#linebreak()UNIVERSITAS NEGERI YOGYAKARTA#linebreak()#year
  ],bold:true)
  let degree-sentence() = centered([
    Ditulis untuk memenuhi sebagian persyaratan guna mendapatkan gelar#linebreak()
    #actual-degree#if not doctoral{[#linebreak()Program Studi #program]}
  ])
  let title-page() = compact({
    centered(upper(meta.title),bold:true)
    if not doctoral{
      v(7mm)
      centered(upper(type-name),bold:true)
    }
    v(1fr)
    logo("cover-logo",50mm)
    v(1fr)
    if not doctoral{degree-sentence();v(1fr)}
    if named{centered([Oleh:#linebreak()#upper(names)#linebreak()NIM #student-id],bold:true)}
    if doctoral{v(1fr);degree-sentence()}
    v(1fr)
    lower-block()
  })
  if print-cover{
    title-page()
    pagebreak()
    v(1fr)
    pagebreak()
  }
  counter(page).update(1)
  metadata("uny-inner")
  invisible-title([HALAMAN JUDUL])
  title-page()
  next()
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:body-leading,spacing:body-leading,first-line-indent:0pt,justify:false)
  show heading:set block(above:body-leading,below:body-leading,sticky:true)
  let front(c) = {
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let abstract-page(en:false) = {
    let content = slot(if en{"abstract-en"}else{"abstract"})
    if present(content){
      invisible-title(if en{[ABSTRACT]}else{[ABSTRAK]})
      compact({
        let title = if en and present(get("title_en")){get("title_en")}else{meta.title}
        let label = if en{[ABSTRACT]}else{[ABSTRAK]}
        if undergraduate{
          centered(upper(title),bold:true)
          if named{centered([#names#linebreak()NIM #student-id])}
          v(5pt)
          centered(label,bold:true)
        }else{
          centered(label,bold:true)
          if named{[#names. ]}
          [#strong(title). #type-name. Yogyakarta: #faculty, Universitas Negeri Yogyakarta, #year.]
          parbreak()
        }
        {
          set par(leading:single-leading,spacing:single-leading,first-line-indent:(amount:10mm,all:true),justify:true)
          content
        }
        v(7pt)
        let keys = if en {meta.keywords_en_list}else{meta.keywords_list}
        if keys.len()>0{[#strong(if en{[Keywords:]}else{[Kata Kunci:]}) #keys.sorted().join(", ")]}
      })
      next()
    }
  }
  abstract-page()
  abstract-page(en:true)
  let info(label,value) = (label,[:],value)
  let info-grid(list) = grid(columns:(34mm,3mm,1fr),align:left+top,row-gutter:3pt,..list.flatten())
  let signature(role,n,id) = compact({
    role
    v(25mm)
    if present(n){n}else{line(length:80%)}
    if present(id){linebreak();[NIP #id]}
  })
  let signature-table(entries) = {
    let row(e) = (e,align(center,line(length:26mm,stroke:0.5pt)),align(center,line(length:19mm,stroke:0.5pt)))
    grid(columns:(1fr,35mm,28mm),column-gutter:4mm,row-gutter:5mm,align:(left+top,center,center),[Nama/Jabatan],[Tanda Tangan],[Tanggal],..entries.map(row).flatten())
  }
  let date-line(k) = centered([Yogyakarta, #get(k)])
  let approval-heading() = {
    centered(upper(meta.title),bold:true)
    if not doctoral{v(8mm);centered(upper(type-name),bold:true)}
    v(7mm)
    centered([#upper(names)#linebreak()NIM #student-id],bold:true)
  }
  let approval-watermark() = {
    if present(slot("approval-watermark")){
      place(center+horizon,logo("approval-watermark",100mm))
    }
  }
  if named{
    front(if undergraduate{[SURAT PERNYATAAN KEASLIAN KARYA]}else{[PERNYATAAN KEASLIAN KARYA]})
    compact({
      [Saya yang bertanda tangan di bawah ini:]
      v(8mm)
      info-grid((info([Nama],names),info([NIM],student-id),info([Program Studi],program),info([Fakultas],faculty),info([Judul],meta.title)))
      v(8mm)
      slot("originality")
      v(6mm)
      align(right,[Yogyakarta, #get("approval_date")#linebreak()Yang menyatakan,#v(20mm)#names#linebreak()NIM #student-id])
    })
    next()
    front([LEMBAR PERSETUJUAN])
    approval-watermark()
    compact({
      approval-heading()
      v(10mm)
      centered([Telah disetujui untuk dipertahankan di depan #if doctoral{[Dewan Penguji Disertasi]}else if masters{[Tim Penguji Hasil Tesis]}else{[Tim Penguji Tugas Akhir]}#linebreak()#faculty Universitas Negeri Yogyakarta#linebreak()Tanggal: #get("approval_date")])
      v(8mm)
      if doctoral{
        centered([TIM PEMBIMBING],bold:true)
        signature-table(for i in range(2){([#advisors.at(i,default:"")#linebreak()#if i==0{[(Promotor)]}else{[(Kopromotor)]}],)})
        date-line("approval_date")
        grid(columns:(1fr,1fr),align:left+top,column-gutter:12mm,
          signature([Dekan/Direktur],get("dean"),get("dean_id")),
          signature([Koordinator Program Studi],get("program_head"),get("head_id")))
      }else{
        grid(columns:(1fr,1fr),align:left+top,column-gutter:12mm,
          signature([Koordinator Program Studi],get("program_head"),get("head_id")),
          signature([Dosen Pembimbing],advisors.first(default:""),advisor-ids.first(default:"")))
      }
      slot("advisor-approval")
    })
    next()
    front([LEMBAR PENGESAHAN])
    approval-watermark()
    compact({
      approval-heading()
      v(8mm)
      centered([Telah dipertahankan di depan #if undergraduate{[Tim Penguji Tugas Akhir]}else if masters{[Dewan Penguji Tesis]}else{[Dewan Penguji Disertasi]}#linebreak()#faculty Universitas Negeri Yogyakarta#linebreak()Tanggal: #get("defense_date")])
      v(7mm)
      centered(if undergraduate{[TIM PENGUJI]}else{[DEWAN PENGUJI]},bold:true)
      let roles=if doctoral{("Ketua/Penguji","Sekretaris/Penguji","Promotor/Penguji","Kopromotor/Penguji","Penguji I","Penguji II")}else if masters{("Ketua/Penguji","Sekretaris/Penguji","Penguji I","Penguji II/Pembimbing")}else{("Ketua Tim Penguji","Sekretaris Tim Penguji","Penguji Utama")}
      signature-table(for i in range(calc.max(roles.len(),committee.len())){([#committee.at(i,default:"")#linebreak()#roles.at(i,default:"Penguji")],)})
      v(5mm)
      centered([Yogyakarta, #get("defense_date")#linebreak()#faculty#linebreak()Universitas Negeri Yogyakarta#linebreak()#if undergraduate{[Dekan,]}else{[Dekan/Direktur,]}])
      v(12mm)
      centered([#get("dean")#linebreak()#if present(get("dean_id")){[NIP #get("dean_id")]}])
      slot("approval")
    })
    next()
  }
  let optional(k,label) = {
    if present(slot(k)){front(label);slot(k);next()}
  }
  optional("motto",[MOTTO])
  if named{optional("dedication",[HALAMAN PERSEMBAHAN])}
  if named and present(slot("acknowledgements")){
    front([KATA PENGANTAR])
    {
      let spacing=if masters{body-leading}else{8.7pt}
      set par(leading:spacing,spacing:spacing)
      slot("acknowledgements")
    }
    v(8mm)
    align(right,[Yogyakarta, #get("approval_date")#linebreak()Penulis,#v(18mm)#names#linebreak()NIM #student-id])
    next()
  }
  context if query(heading.where(outlined:true)).len()>1{
    front([DAFTAR ISI])
    compact({
      align(right,[Halaman])
      show outline.entry:e=>{
        let elem=e.element
        let prefix=if elem.numbering==none{[]}else if e.level==1 and elem.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(elem.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:single-leading,link(elem.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*5mm)#prefix#if e.level==1 and elem.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listing(label,target) = context if query(target).len()>0{
    front(label)
    compact({align(right,[Halaman]);outline(title:none,target:target)})
    next()
  }
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  optional("symbols",[DAFTAR ISTILAH])
  set page(numbering:"1")
  counter(page).update(1)
  metadata("uny-main")
  counter(heading).update(0)
  let reset() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  reset()
  let in-appendix=state("uny-app",false)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  set figure.caption(position:top,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:single-leading,spacing:single-leading,justify:false)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,c))
  show figure:set block(above:body-leading,below:body-leading)
  set table(stroke:0.45pt+black,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single-leading,spacing:single-leading,justify:false)
  show table.cell:c=>block(width:100%,inset:2pt,c.body)
  set math.equation(numbering:"(1)",supplement:[Persamaan])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  {
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      let n=a.last()
      if a.len()==1{[BAB #numbering("I",n)#linebreak()]}else if a.len()==2{numbering("A.",n)}else if a.len()==3{numbering("1.",n)}else if a.len()==4{numbering("a.",n)}else{numbering("1)",n)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:body-leading,sticky:true)
    show heading.where(level:1):h=>{next();upper(h)}
    slot("body")
  }
  if present(slot("bibliography")){
    next()
    front([DAFTAR PUSTAKA])
    render-bib(slot("bibliography"),size:12pt,leading:single-leading,hanging-indent:1.27cm,entry-spacing:body-leading)
  }
  if present(slot("appendix")){
    next()
    in-appendix.update(true)
    counter(heading).update(0)
    reset()
    set figure(numbering:"1")
    set math.equation(numbering:"(1)")
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1.",ns.pos().last())]}else{numbering("1.",ns.pos().last())},supplement:[Lampiran])
    show heading.where(level:1):h=>{next();h}
    let a=slot("appendix")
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
