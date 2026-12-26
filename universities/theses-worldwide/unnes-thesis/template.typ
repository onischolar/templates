#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let degree=g("degree_type",d:"Skripsi")
  let doctoral=degree=="Disertasi"
  let masters=degree=="Tesis"
  let level=if doctoral{"Doktor"}else if masters{"Magister"}else{"Sarjana"}
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let program=g("program")
  let faculty=g("faculty")
  let diploma=g("degree_name",d:level)
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let advisor-ids=if named{lines(g("advisor_id"))}else{()}
  let committee=if named{lines(g("committee"))}else{()}
  let committee-ids=if named{lines(g("committee_ids"))}else{()}
  let chapter=state("unnes-chapter","")
  let stage=g("defense_stage",d:"Tertutup")
  let next()=pagebreak(weak:true)
  let marker(k)=query(metadata.where(value:k)).first(default:none)
  let first-p(k)=if marker(k)!=none{marker(k).location().page()}else{0}
  let body-started()=first-p("unnes-body")>0 and here().page()>=first-p("unnes-body")
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:true,first-line-indent:(amount:12mm,all:true))
  set page(paper:"a4",margin:(left:4cm,right:3cm,top:3cm,bottom:3cm),numbering:"i",header:none,footer-descent:1cm - 12pt,
    footer:context{
      if body-started(){
        align(center,move(dx:-5mm,str(here().page() - first-p("unnes-body") + 1)))
      }else if first-p("unnes-title")>0 and here().page()>first-p("unnes-title"){
        align(center,move(dx:-5mm,numbering("i",here().page() - first-p("unnes-title") + 1)))
      }
    })
  let compact(c)={
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    c
  }
  let ctr(c,size:12pt,bold:false)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let logo()=if has(s("cover-logo")){
    show figure:set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    show image:set image(width:35mm,height:35mm,fit:"contain")
    align(center,s("cover-logo"))
  }else{v(35mm)}
  let invisible(c)={
    show heading:_=>[]
    heading(level:1,numbering:none,outlined:true,c)
  }
  let cover()=compact({
    logo()
    v(9mm)
    ctr(upper(meta.title),size:14pt,bold:true)
    v(8mm)
    ctr(degree,size:14pt,bold:true)
    v(3mm)
    ctr([diajukan sebagai salah satu syarat untuk memperoleh gelar#linebreak()#diploma])
    v(1fr)
    if named{ctr([oleh#linebreak()#names#linebreak()#id])}
    v(1fr)
    ctr([#upper(program)#linebreak()#upper(faculty)#linebreak()UNIVERSITAS NEGERI SEMARANG#linebreak()SEMARANG, #g("year")],bold:true)
  })
  if g("printing")=="print"{cover();next()}
  counter(page).update(1)
  metadata("unnes-title")
  invisible([HALAMAN JUDUL])
  cover()
  next()
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let row(k,v)=(k,[:],v)
  let identity()=grid(columns:(37mm,3mm,1fr),align:left+top,row-gutter:4pt,..row([nama],names),..row([NIM],id),..row([Prodi/Fakultas],[#program / #faculty]))
  let sign(role,n,i)=block(width:100%,align(left,compact({
    role
    v(24mm)
    if has(n){n}else{line(length:85%)}
    if has(i){linebreak();[NIP #i]}
  })))
  if named{
    front(if doctoral{[PERSETUJUAN PROMOTOR DISERTASI]}else if masters{[PERSETUJUAN PEMBIMBING TESIS]}else{[PERSETUJUAN PEMBIMBING]})
    compact({
      v(10mm)
      [#degree berjudul “#meta.title” yang disusun oleh]
      v(4pt)
      identity()
      v(4pt)
      [telah disetujui untuk diajukan ke #if doctoral{if stage=="Seminar Hasil"{[Seminar Hasil]}else{[Ujian Disertasi (#stage)]}}else if masters{[Ujian Tesis]}else{[ujian skripsi]}.]
      v(14mm)
      align(right,[Semarang, #g("approval_date")])
      v(8pt)
      if doctoral{
        grid(columns:(1fr,1fr),align:left+top,column-gutter:14mm,
          sign([Kopromotor 1],advisors.at(1,default:""),advisor-ids.at(1,default:"")),
          sign([Kopromotor 2],advisors.at(2,default:""),advisor-ids.at(2,default:"")))
        v(10mm)
        align(center,block(width:55%,sign([Promotor],advisors.first(default:""),advisor-ids.first(default:""))))
      }else if masters{
        grid(columns:(1fr,1fr),align:left+top,column-gutter:14mm,
          sign([Pembimbing 1],advisors.at(0,default:""),advisor-ids.at(0,default:"")),
          sign([Pembimbing 2],advisors.at(1,default:""),advisor-ids.at(1,default:"")))
      }else{
        align(right,block(width:45%,sign([Pembimbing],advisors.first(default:""),advisor-ids.first(default:""))))
      }
      s("advisor-approval")
    })
    next()
    front(if doctoral{if stage=="Seminar Hasil"{[PENGESAHAN PENGUJI SEMINAR HASIL]}else{[PENGESAHAN PENGUJI DISERTASI#linebreak() #text("(" + upper(stage) + ")")]}}else if masters{[PENGESAHAN PENGUJI TESIS]}else{[PENGESAHAN PENGUJI]})
    compact({
      v(5mm)
      [#degree berjudul “#meta.title” yang disusun oleh]
      identity()
      [telah dipertahankan dalam #if doctoral{if stage=="Seminar Hasil"{[Seminar Hasil]}else{[Ujian Disertasi (#stage)]}}else if masters{[Ujian Tesis]}else{[ujian skripsi]} pada tanggal #g("defense_date").]
      v(8mm)
      ctr([Tim Penguji])
      let roles=if doctoral{
        if stage=="Seminar Hasil"{("Ketua Penguji","Sekretaris/Penguji 5","Penguji 1","Penguji 2 (Kopromotor 2)","Penguji 3 (Kopromotor 1)","Penguji 4 (Promotor)")}else{("Ketua Penguji","Sekretaris/Penguji 6","Penguji 1","Penguji 2","Penguji 3 (Kopromotor 2)","Penguji 4 (Kopromotor 1)","Penguji 5 (Promotor)")}
      }else if masters{("Ketua Penguji","Sekretaris/Penguji 4","Penguji 1","Penguji 2/Pembimbing 2","Penguji 3/Pembimbing 1")}else{("Ketua Penguji","Sekretaris","Penguji 1","Penguji 2")}
      {
        set table(stroke:.5pt,align:left+top,inset:4pt)
        show table.cell:c=>block(width:100%,inset:4pt,align(left+top,c.body))
        table(columns:(3fr,2fr),..(for i in range(calc.max(roles.len(),committee.len())){
          (table.cell(align:left+top,[#strong(roles.at(i,default:"Penguji"))#linebreak()#committee.at(i,default:"")#linebreak()NIP #committee-ids.at(i,default:"")]),table.cell(align:left+top,block(height:16mm)))
        }))
      }
      s("approval")
    })
    next()
    front([PERNYATAAN])
    {
      set par(first-line-indent:0pt)
      s("originality")
      v(14mm)
      align(right,block(width:50%,compact([Semarang, #g("approval_date")#linebreak()Yang menyatakan,#v(20mm) (Materai 10.000)#v(18mm)#names#linebreak()#id])))
    }
    next()
  }
  if has(s("motto")) or (named and has(s("dedication"))){
    front([MOTO DAN PERSEMBAHAN])
    if has(s("motto")){strong([Moto]);parbreak();s("motto")}
    if named and has(s("dedication")){v(10mm);strong([Persembahan]);parbreak();s("dedication")}
    next()
  }
  let summary(en:false)={
    let content=s(if en{"abstract-en"}else{"abstract"})
    if has(content){
      front(if en{[ABSTRACT]}else{[ABSTRAK]})
      {
        set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:true)
        if named{[#if has(names){[#names. ]}#if has(g("year")){[#g("year"). ]}#emph(if en and has(g("title_en")){g("title_en")}else{meta.title}). #(degree,program,faculty,"Universitas Negeri Semarang").filter(has).join(", "). #if advisors.len()>0{[#if en{[Advisors:]}else{[Pembimbing:]} #advisors.join("; ").]}];parbreak()}
        content
        parbreak()
        let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
        if keys.len()>0{[#strong(if en{[Keywords:]}else{[Kata kunci:]}) #keys.join(", ")]}
      }
      next()
    }
  }
  summary()
  summary(en:true)
  if named and has(s("acknowledgements")){
    front([PRAKATA])
    s("acknowledgements")
    v(8mm)
    align(right,[Semarang, #g("year")#linebreak()Penulis])
    next()
  }
  context if query(heading.where(outlined:true)).len()>1{
    front([DAFTAR ISI])
    compact({
      align(right,[Halaman])
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #counter(heading).at(x.location()).first()#text(". ")]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:4pt,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:4pt,[#h((e.level - 1)*6mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      outline(title:none,depth:4)
    })
    next()
  }
  let listof(label,target)=context if query(target).len()>0{
    front(label)
    compact({align(right,[Halaman]);outline(title:none,target:target)})
    next()
  }
  listof([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  listof([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  if has(s("symbols")){front([DAFTAR ISTILAH]);s("symbols");next()}
  listof([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  set page(numbering:"1")
  counter(page).update(1)
  metadata("unnes-body")
  counter(heading).update(0)
  let resets()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  resets()
  let fnum(n)=if chapter.get()!=""{[#chapter.get().#n]}else{str(n)}
  set figure(numbering:n=>fnum(n),gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  show figure:set block(above:8.7pt,below:8.7pt)
  show table.cell:set text(size:11pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  show table.cell:c=>block(width:100%,inset:2pt,c.body)
  set math.equation(numbering:n=>[(#fnum(n))],supplement:[Persamaan])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  {
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[BAB #n.first()#text(". ")]}else{numbering("1.1.1.1",..n)}
    },supplement:[Bab])
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:0pt,below:8.7pt,sticky:true)
    show heading.where(level:1):h=>{
      next()
      chapter.update(str(counter(heading).at(h.location()).first()))
      resets()
      upper(h)
    }
    s("body")
  }
  if has(s("bibliography")){
    next()
    front([DAFTAR PUSTAKA])
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:12mm,entry-spacing:8.7pt)
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1.",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{
      next()
      chapter.update(numbering("A",counter(heading).at(h.location()).first()))
      resets()
      h
    }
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
  if named and has(s("biography")){next();front([LAMPIRAN BIODATA PENULIS]);s("biography")}
}
