#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let level=g("degree_type",d:"S1")
  let work=if level=="S3"{"Disertasi"}else if level=="S2"{"Tesis"}else{"Skripsi"}
  let qualification=if level=="S3"{"Doktor"}else if level=="S2"{"Magister"}else{"Sarjana"}
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let program=g("program")
  let faculty=g("faculty")
  let year=g("year")
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let advisor-ids=if named{lines(g("advisor_id"))}else{()}
  let next()=pagebreak(weak:true)
  let spacing=13.8pt*1.5 - 12pt
  let single=1.8pt
  let sequential=g("numbering_mode")=="sequential"
  let pt()=if sequential{"1"}else{n=>[#counter(heading).get().first().#n]}
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.7mm,all:true))
  set page(paper:"a4",margin:(left:4cm,right:3cm,top:4cm,bottom:3cm),numbering:none,header:none)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  ctr(upper(meta.title))
  v(17mm)
  if has(s("cover-logo")){
    show figure:set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    show image:set image(width:32mm,height:32mm,fit:"contain")
    align(center,s("cover-logo"))
  }else{v(32mm)}
  v(12mm)
  ctr(upper(work))
  v(8mm)
  ctr([diajukan untuk memenuhi sebagian syarat untuk memperoleh gelar #qualification pada Program Studi #program])
  v(1fr)
  if named{ctr([Oleh:#linebreak()#names#linebreak()#id])}
  v(1fr)
  ctr([PROGRAM STUDI #upper(program)#linebreak()#upper(faculty)#linebreak()UNIVERSITAS PENDIDIKAN INDONESIA#linebreak()#year])
  next()
  set page(numbering:"i",number-align:center+bottom)
  counter(page).update(1)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:spacing,sticky:true)
  let front(c)={show heading:set align(center);heading(level:1,numbering:none,outlined:true,c)}
  let sig(role,n,i)=block(width:100%,compact({ctr(role);v(15mm);ctr(if has(n){underline(n)}else{line(length:55mm)});if has(i){ctr([NIP #i])}}))
  if named{
    {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN PENGESAHAN]}
    ctr(upper(names))
    ctr(upper(meta.title))
    v(12mm)
    ctr(if level=="S3"{[disetujui dan disahkan oleh panitia disertasi:]}else{[disetujui dan disahkan oleh pembimbing:]})
    if level=="S3"{
      sig([Promotor],advisors.at(0,default:""),advisor-ids.at(0,default:""))
      sig([Kopromotor],advisors.at(1,default:""),advisor-ids.at(1,default:""))
      sig([Anggota],advisors.at(2,default:""),advisor-ids.at(2,default:""))
    }else{
      sig([Pembimbing I],advisors.at(0,default:""),advisor-ids.at(0,default:""))
      sig([Pembimbing II],advisors.at(1,default:""),advisor-ids.at(1,default:""))
    }
    sig([Mengetahui,#linebreak()Ketua Program Studi #program],g("program_head"),g("head_id"))
    s("approval")
    next()
    front([PERNYATAAN BEBAS PLAGIARISME])
    v(10mm)
    compact({
      [Saya yang bertanda tangan di bawah ini:]
      grid(columns:(36mm,3mm,1fr),align:left+top,row-gutter:3pt,
        [Nama],[:],names,[NIM],[:],id,[Program Studi],[:],program,[Judul Karya],[:],meta.title)
    })
    v(5mm)
    {
      set par(first-line-indent:0pt,justify:false,leading:single,spacing:single)
      if has(s("originality")){s("originality")}else{
        align(center,[Dengan ini menyatakan bahwa karya tulis ini merupakan hasil kerja saya sendiri. Saya menjamin bahwa seluruh isi karya ini, baik sebagian maupun keseluruhan, bukan merupakan plagiarisme dari karya orang lain, kecuali pada bagian yang telah dinyatakan dan disebutkan sumbernya dengan jelas.])
        v(6mm)
        align(center,[Jika di kemudian hari ditemukan pelanggaran terhadap etika akademik atau unsur plagiarisme, saya bersedia menerima sanksi sesuai peraturan yang berlaku di Universitas Pendidikan Indonesia.])
      }
    }
    v(15mm)
    ctr([Bandung, #g("approval_date")])
    v(10mm)
    ctr([Tanda tangan: #box(line(length:45mm))#linebreak() #if has(names){[(#names)]}])
    next()
  }
  if named and has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if en{[ABSTRACT]}else{[ABSTRAK]})
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
      a
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#strong(if en{[Keywords:]}else{[Kata kunci:]}) #k.join(", ")]}
      next()
    }
  }
  summary()
  summary(en:true)
  if has(s("abstract-other")){front([ABSTRAK BAHASA ASING]);compact(s("abstract-other"));next()}
  context if query(heading.where(outlined:true)).len()>1 {
    front([DAFTAR ISI])
    compact({
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:single,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact(outline(title:none,target:target));next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  if has(s("symbols")){front([DAFTAR SINGKATAN]);s("symbols");next()}
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering:pt(),gap:4pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,if c.position==top{strong(c)}else{c}))
  show figure:set block(above:spacing,below:spacing)
  set table(stroke:.5pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show table.cell:c=>block(width:100%,inset:3pt,align(if c.y==0{center+top}else{left+top},c.body))
  set math.equation(numbering:if sequential{"(1)"}else{n=>[(#counter(heading).get().first().#n)]},supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:1):set block(above:0pt,below:spacing,sticky:true)
    show heading.where(level:1):h=>{
      next()
      if not sequential{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
      upper(h)
    }
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{numbering("1.1.1",..n)}},supplement:[Bab])
    s("body")
  }
  if has(s("bibliography")){next();front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:single)}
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
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
  if has(s("ai-logbook")){
    next()
    front([LAMPIRAN LOGBOOK PENGGUNAAN AI])
    show figure:set figure(numbering:none,outlined:false)
    s("ai-logbook")
  }

}
