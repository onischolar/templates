#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).join(", ")}else{""}
  let kind=g("degree_type",d:"Skripsi")
  let ug=kind=="Skripsi"
  let study=g("program",d:"")
  let dep=g("department")
  let advisors=if named {g("advisor").split("\n").filter(has)}else{()}
  let ids=if named {g("advisor_id").split("\n").filter(has)}else{()}
  let pitch=if ug {20.7pt}else{27.6pt}
  let lead=pitch - 12pt
  let next()=pagebreak(weak:true)
  let phase=state("unair-phase",0)
  let chapter=state("unair-chapter","")
  let is-chapter=()=>query(heading.where(level:1)).any(h=>h.numbering!=none and h.location().page()==here().page())
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"id",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set page(paper:"a4",margin:if ug {(left:30mm,right:25mm,top:25mm,bottom:25mm)}else{(left:40mm,right:30mm,top:40mm,bottom:30mm)},numbering:"i",footer:context {
    let p=phase.get()
    if p==1 and (ug or not query(heading.where(body:[LEMBAR JUDUL])).any(h=>h.location().page()==here().page()) and not query(heading.where(level:1)).any(h=>h.location().page()==here().page() and repr(h.body).contains("PENGESAHAN"))) {align(center,counter(page).display("i"))}
    if p==2 and ((ug and not is-chapter()) or (not ug and is-chapter())) {align(center,counter(page).display("1"))}
    if p==4 and not ug {align(center,counter(page).display("1"))}
  },header:context {
    if phase.get()==2 and not ug and not is-chapter() and not query(heading.where(body:[DAFTAR PUSTAKA])).any(h=>h.location().page()<=here().page()){align(right,counter(page).display("1"))}
  })
  set par(leading:lead,spacing:lead,first-line-indent:(amount:if ug {10mm}else{13mm},all:true),justify:true)
  let single(c)={
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    c
  }
  let centered(c,size:12pt,bold:false)=block(width:100%,{
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let title(c)=centered(c,size:if ug{12pt}else{14pt},bold:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:lead,first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:if ug {lead}else{3*13.8pt - 12pt},sticky:true)
  show heading.where(level:3):set text(weight:if ug{"bold"}else{"regular"})
  show heading.where(level:4):set text(weight:if ug{"bold"}else{"regular"})
  let front(c,outlined:true)=align(center,heading(level:1,numbering:none,outlined:outlined,c))
  let hidden(c)={show heading: _=>[];heading(level:1,numbering:none,outlined:true,c)}
  let logo={
    if has(s("cover-logo")){
      show figure:set figure(outlined:false)
      show figure:f=>f.body
      show image:set image(width:60mm)
      align(center,s("cover-logo"))
    }else{v(60mm)}
  }
  let cover()={
    set page(margin:if ug {(left:30mm,right:25mm,top:25mm,bottom:25mm)}else{30mm})
    set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
    align(center,{
      v(12mm)
      if not ug {text(size:14pt,weight:"bold",upper(kind));parbreak();v(8mm)}
      text(size:18pt,weight:"bold",upper(meta.title))
      if ug {parbreak();v(8mm);text(size:14pt,weight:"bold",upper(kind))}
      v(15mm)
      logo
      v(12mm)
      if named {text(size:14pt,weight:"bold",upper(names));linebreak();text(size:14pt,weight:"bold",[NIM #g("student_id")])}
      v(1fr)
      text(size:14pt,weight:"bold",[PROGRAM STUDI #if ug{[S-1]}else{[S2]} #upper(study)#linebreak()#if has(dep){[DEPARTEMEN #upper(dep)#linebreak()]}FAKULTAS SAINS DAN TEKNOLOGI#linebreak()UNIVERSITAS AIRLANGGA#linebreak()#g("year")])
    })
  }
  cover()
  next()
  phase.update(1)
  counter(page).update(1)
  hidden([LEMBAR JUDUL])
  if not ug {cover();next()}
  else {cover();next()}
  let info(rows)=grid(columns:(auto,auto,1fr),align:left+top,column-gutter:6pt,row-gutter:5pt,..rows.map(((a,b))=>(a,[:],b)).flatten())
  let signatures()=grid(columns:(1fr,1fr),align:center+top,column-gutter:8mm,..(range(2).map(i=>block(width:100%,{
    [Pembimbing #numbering("I",i+1),]
    v(18mm)
    advisors.at(i,default:"")
    linebreak()
    [NIP. #ids.at(i,default:"")]
  }))))
  if named {
    if ug {
      hidden([LEMBAR PERNYATAAN])
      title(upper(meta.title))
      v(12mm)
      title([SKRIPSI])
      centered([Sebagai Salah Satu Syarat untuk Memperoleh#linebreak()Gelar #g("degree_name",d:"Sarjana Sains") pada#linebreak()Fakultas Sains dan Teknologi Universitas Airlangga])
      v(12mm)
      centered([#names#linebreak()NIM #g("student_id")])
      v(12mm)
      centered([Disetujui oleh:])
      v(8mm)
      signatures()
      if has(s("originality")){s("originality")}
      next()
    }
    front([LEMBAR PENGESAHAN NASKAH #upper(kind)])
    v(10mm)
    if ug {
      single(info((([Judul],meta.title),([Penyusun],names),([NIM],g("student_id")),([Tanggal Ujian],g("approval_date")))))
    }else {
      centered([Naskah tesis ini telah disetujui#linebreak()Pada tanggal #g("approval_date")])
      v(7mm)
      centered([Oleh:#linebreak()#names#linebreak()NIM #g("student_id")],bold:true)
    }
    v(10mm)
    centered([Disetujui oleh:])
    v(8mm)
    signatures()
    v(10mm)
    centered([Mengetahui,#linebreak()#if ug{[Ketua Departemen #dep]}else{[DEKAN]}#linebreak()FAKULTAS SAINS DAN TEKNOLOGI#linebreak()UNIVERSITAS AIRLANGGA])
    v(15mm)
    centered(if ug{g("program_head")}else{g("dean")})
    if has(s("approval")){s("approval")}
    next()
    if ug {
      front([PEDOMAN PENGGUNAAN SKRIPSI])
      if has(s("usage")){s("usage")}else{[Skripsi tersedia sebagai rujukan ilmiah di perpustakaan Universitas Airlangga. Pengutipan harus mengikuti kaidah ilmiah dan ketentuan hak cipta yang berlaku.]}
      next()
    }else{
      front([SURAT PERNYATAAN ORISINALITAS])
      if has(s("originality")){s("originality")}else{
        [Yang bertanda tangan di bawah ini:]
        v(5mm)
        info((([Nama],names),([NIM],g("student_id")),([Program Studi],study),([Fakultas],[Sains dan Teknologi])))
        v(6mm)
        [Saya menyatakan bahwa tesis berjudul “#meta.title” adalah karya saya sendiri. Saya bertanggung jawab atas keaslian dan penggunaan sumber dalam tesis ini.]
        v(15mm)
        align(right,[Surabaya, #g("approval_date")#v(18mm)#names#linebreak()NIM #g("student_id")])
      }
      next()
    }
    if has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
  }
  let abstract-page(en:false)={
    front(if en{[ABSTRACT]}else{[ABSTRAK]})
    single({
      set par(first-line-indent:(amount:10mm,all:true))
      s(if en{"abstract-en"}else{"abstract"})
      parbreak()
      let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
      if keys.len()>0{[#if en{[Keywords:]}else{[Kata Kunci:]} #keys.join(", ")]}
    })
    next()
  }
  if has(s("abstract")){abstract-page()}
  if has(s("abstract-en")){abstract-page(en:true)}
  context if query(heading.where(outlined:true)).len()>0{
    front([DAFTAR ISI],outlined:false)
    single({
      show outline.entry.where(level:1): it=>{
        let h=it.element
        if h.numbering!=none and h.supplement==[Bab] {
          let n=counter(heading).at(h.location()).first()
          link(h.location(),it.indented([BAB #numbering("I",n)],[#upper(it.body()) #box(width:1fr,repeat[.]) #it.page()]))
        }else{it}
      }
      outline(title:none,depth:if ug{3}else{4})
    })
    next()
  }
  let listof(c,t)=context if query(t).len()>0{front(c);single(outline(title:none,target:t));next()}
  listof([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  if has(s("abbreviations")){front([DAFTAR SINGKATAN]);single(s("abbreviations"));next()}
  if has(s("symbols")){front([DAFTAR SIMBOL]);single(s("symbols"));next()}
  context if query(heading.where(supplement:[Lampiran])).len()>0{
    front([DAFTAR LAMPIRAN])
    single(outline(title:none,target:heading.where(supplement:[Lampiran]),depth:1))
    next()
  }
  phase.update(2)
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  let reset-floats()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let fnum(n)=if chapter.get()==""{str(n)}else{[#chapter.get().#n]}
  set figure(numbering:fnum,gap:lead)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:if ug{[. ]}else{[ ]})
  show figure.caption:set par(first-line-indent:0pt,leading:if ug{1.8pt}else{8.7pt},spacing:if ug{1.8pt}else{8.7pt},justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(if ug{left}else{center},c))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show table.cell:set text(hyphenate:true)
  show table.cell: it=>block(width:100%,inset:(left:1pt,right:1pt,top:2pt,bottom:2pt),it.body)
  set table(align:left+top)
  show figure.where(kind:table): f=>context {
    if ug {f}
    else {
      let t=f.body.fields().at("children",default:(f.body,)).first()
      let hd=t.fields().at("children",default:()).first(default:none)
      if f.caption==none or hd==none or hd.func()!=table.header {f}
      else {
        let n=t.columns.len()
        let equal=t.columns.all(x=>x==auto)
        let available=140mm
        let tw=if equal{available}else{measure(t,width:available).width}
        set table(stroke:(x,y)=>(left:if n>2 and x>0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
        show table.cell: cell=>context {
          let head=cell.y==0
          let cont=head and here().page()>f.location().page()
          let cap=if cont{
            let prefix=chapter.at(f.location())
            let num=f.caption.counter.at(f.location()).first()
            block(width:tw,above:0pt,below:0pt,fill:white,inset:(bottom:8pt),align(center,single([Tabel #prefix.#num #f.caption.body (sambungan)])))
          }else{[]}
          let gap=if cont{measure(cap,width:tw).height}else{0pt}
          block(width:if equal{tw*cell.colspan/n}else{auto},above:0pt,below:0pt,{
            if head and cell.x==0 {
              if cont{place(top+left,cap)}
              place(top+left,dy:gap,line(length:tw,stroke:.5pt))
              place(top+left,dy:gap+2pt,line(length:tw,stroke:.5pt))
            }
            if cont{v(gap,weak:false)}
            if head{v(3pt)}
            block(width:100%,inset:2pt,cell.body)
          })
        }
        f
      }
    }
  }

  set math.equation(numbering:n=>[(#fnum(n))],supplement:[Persamaan],number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.8pt,spacing:1.8pt)
  {
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1 {[BAB #numbering("I",ns.first())#linebreak()]}else{numbering("1.1.1.1",..ns)}
    },supplement:[Bab])
    show heading.where(level:1):set text(size:if ug{12pt}else{14pt})
    show heading.where(level:1):set par(leading:1.8pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:2*20.7pt - 12pt)
    show heading.where(level:1):h=>{
      next()
      chapter.update(str(counter(heading).at(h.location()).first()))
      reset-floats()
      upper(h)
    }
    s("body")
  }
  if has(s("bibliography")){
    next()
    if not ug {phase.update(3)}
    front([DAFTAR PUSTAKA])
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:15mm)
  }
  if has(s("appendix")){
    next()
    phase.update(if ug{3}else{4})
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1 {[Lampiran #numbering(if ug{"I"}else{"1"},ns.first())]}else{numbering("A.1.1",..ns)}
    },supplement:[Lampiran])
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
