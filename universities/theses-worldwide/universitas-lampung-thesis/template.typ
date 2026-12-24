#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("degree_type",d:"S1")
  let ug=mode=="S1"
  let phd=mode=="S3"
  let numbered=g("numbering_mode",d:"numbered")=="numbered"
  let work=if ug{"Skripsi"}else if phd{"Disertasi"}else{"Tesis"}
  let qualification=g("degree_name",d:if ug{"Sarjana"}else if phd{"Doktor"}else{"Magister"})
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let program=g("program")
  let year=g("year")
  let city=g("city",d:"Bandar Lampung")
  let department=g("department")
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let next()=pagebreak(weak:true)
  let fs=12pt
  let spacing=8.7pt
  let single=1.8pt
  let pt()=n=>[#counter(heading).get().first().#n]
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:fs,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:false,first-line-indent:(amount:10mm,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context if not main() and not page-here("unnumbered"){align(right,counter(page).display("i"))}
  let header()=context if main() and not page-here("chapter-start") and not page-here("unnumbered"){align(right,counter(page).display("1"))}
  set page(paper:"a4",margin:(left:4cm,right:3cm,top:3cm,bottom:3cm),numbering:"i",header:header(),footer:footer(),footer-descent:13.8pt,header-ascent:13.8pt)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let faculty=g("faculty")
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:40mm,height:40mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(40mm)}
  }
  let fields(..kv)=compact(grid(columns:(37mm,3mm,1fr),align:left+top,row-gutter:8.7pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let cover(outer:false)={
    v(3cm)
    ctr(upper(meta.title),bold:true)
    v(1fr)
    if outer{ctr([(#work)],bold:true);v(1fr)}
    ctr([Oleh],bold:true)
    ctr([#upper(names)#if outer{linebreak();[NPM #id]}],bold:true)
    if not outer{
      v(1fr)
      ctr(work,bold:true)
      v(5mm)
      ctr([Sebagai Salah Satu Syarat untuk Mencapai Gelar#linebreak()#upper(qualification)],bold:true)
      v(6mm)
      ctr([Pada#linebreak()#if has(department){[Jurusan #department#linebreak()]}else if has(program){[Program Studi #program#linebreak()]}#faculty Universitas Lampung],bold:true)
    }
    v(1fr)
    logo()
    v(1fr)
    ctr([#upper(faculty)#linebreak()UNIVERSITAS LAMPUNG#linebreak()BANDAR LAMPUNG#linebreak()#year],bold:true)
  }
  let oddnext()=next()
  metadata("unnumbered")
  cover(outer:true)
  next()
  metadata("unnumbered")
  cover()
  next()
  show heading.where(level:1):set text(size:fs,weight:"bold")
  show heading.where(level:2):set text(size:fs,weight:"bold")
  show heading.where(level:3):set text(size:fs,weight:"bold")
  show heading.where(level:4):set text(size:fs,weight:"bold")
  show heading.where(level:5):set text(size:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show heading:set block(above:29.4pt,below:29.4pt,sticky:true)
  let front(c,listed:true)={
    v(3cm)
    show heading:set align(center)
    show heading:set block(above:0pt,below:43.2pt,sticky:true)
    heading(level:1,numbering:none,outlined:listed,c)
  }
  let examiners=if named{lines(g("committee"))}else{()}
  let signed-field(value)={for (i,x) in value.split(";").enumerate(){if i>0{linebreak()};x}}
  let person(label,value)=compact([#label#v(13mm)#signed-field(value)])
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      metadata("unnumbered")
      v(3cm)
      ctr(if en{[ABSTRACT]}else{[ABSTRAK]},bold:true)
      v(15.6pt)
      ctr(upper(if en and has(g("title_en")){g("title_en")}else{meta.title}),bold:true)
      v(29.4pt)
      ctr(if en{[By]}else{[Oleh]},bold:true)
      v(15.6pt)
      ctr(names,bold:true)
      v(43.2pt)
      set par(leading:single,spacing:single,first-line-indent:(amount:10mm,all:true),justify:false)
      a
      parbreak()
      v(single+fs)
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata kunci:]} #k.join(", ")]}
      next()
    }
  }
  if has(s("watermark")){metadata("unnumbered");show figure:f=>f.body;align(horizon+center,s("watermark"));next()}
  summary()
  summary(en:true)
  let approve(exam:false)={
    metadata("unnumbered")
    v(3cm)
    if exam{
      ctr([MENGESAHKAN],bold:true)
      v(43.2pt)
      compact([1. Tim Penguji])
      for (i,n) in examiners.enumerate(){
        v(9mm)
        compact(grid(columns:(27mm,3mm,1fr,27mm),align:left+top,if i==0{[Ketua]}else if i==1{[Sekretaris]}else{[Anggota]},[:],signed-field(n),line(length:27mm,stroke:.5pt)))
      }
      s("examination")
      v(8mm)
      compact([2. #if ug{[Dekan #faculty]}else{[Dekan/Direktur Program Pascasarjana]}])
      v(18mm)
      compact(g("director"))
      v(12mm)
      compact([Tanggal Lulus Ujian #work: #g("approval_date")])
    }else{
      fields(([Judul #work],upper(meta.title)),([Nama Mahasiswa],names),([Nomor Pokok Mahasiswa],id),([Program Studi],program),([Fakultas],faculty))
      v(12mm)
      ctr([MENYETUJUI],bold:true)
      v(6mm)
      ctr([1. Komisi Pembimbing])
      compact(grid(columns:(1fr,1fr),column-gutter:8mm,align:left+top,person([],advisors.at(0,default:"")),person([],advisors.at(1,default:""))))
      if advisors.len()>2{for n in advisors.slice(2){compact(person([],n))}}
      s("approval")
      v(9mm)
      ctr(if ug{[2. Ketua Jurusan #department]}else{[2. Ketua Program Studi #program]})
      v(15mm)
      ctr(if ug{g("department_head")}else{g("program_head")})
    }
    next()
  }
  if named{
    if advisors.len()>0 or has(s("approval")){approve()}
    if examiners.len()>0 or has(s("examination")){approve(exam:true)}
    if has(s("originality")){metadata("unnumbered");front([PERNYATAAN ORISINALITAS],listed:false);s("originality");next()}
    if has(s("vita")){metadata("unnumbered");front([RIWAYAT HIDUP],listed:false);s("vita");next()}
  }
  counter(page).update(1)
  if named and has(s("dedication")){align(horizon+center,s("dedication"));next()}
  if named and has(s("acknowledgements")){front([SANWACANA],listed:false);s("acknowledgements");v(9mm);align(right,[#city, #g("approval_date")#v(12mm)#names]);next()}
  context if query(heading.where(outlined:true)).len()>0 {
    front([DAFTAR ISI],listed:false)
    compact({
      set par(leading:single,spacing:single)
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{if numbered{[#numbering("I",counter(heading).at(x.location()).first()). ]}else{[]}}else if x.supplement==[Lampiran]{[#e.prefix() ]}else{if numbered{[#e.prefix() ]}else{[]}}
        block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else if x.body==[HALAMAN PENGESAHAN]{[LEMBAR PENGESAHAN]}else if x.body==[HALAMAN PERSETUJUAN PENGUJI]{[LEMBAR PERSETUJUAN PENGUJI]}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      align(right,[Halaman])
      outline(title:none,depth:4)
    })
    oddnext()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:spacing);grid(columns:(1fr,auto),align:left+top,if target==figure.where(kind:table,outlined:true){[Tabel]}else{[Gambar]},[Halaman]);show outline.entry:e=>{let x=e.element;let pre=numbering(x.numbering,..counter(figure.where(kind:x.kind)).at(x.location()));block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#pre #e.body() #box(width:1fr,repeat[.])],e.page())))};outline(title:none,target:target)});oddnext()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  
  if has(s("symbols")){front([DAFTAR SIMBOL DAN SINGKATAN]);s("symbols");next()}
  

  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:"1",gap:15.6pt)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    let num=numbering(c.numbering,..c.counter.get())
    let raw=c.body.fields().at("text",default:"")
    let short=c.position==bottom and raw!="" and raw.split(" ").len()<=4
    let caption-text=if c.position==bottom and not raw.ends-with("."){[#c.body.]}else{c.body}
    block(width:100%,sticky:c.position==top,{
      set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
      if short{align(center,[#c.supplement #num. #caption-text])}else{align(left,grid(columns:(auto,1fr),column-gutter:3pt,align:left+top,[#c.supplement #num.],caption-text))}
    })
  }
  show figure:set block(above:29.4pt,below:29.4pt)
  set table(align:left+top)
  show table.cell:set text(size:fs)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption!=none and hd!=none and hd.func()==table.header{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=140mm
      let tw=if equal{available}else{measure(t,width:available).width}
      set table(stroke:(x,y)=>(top:none,bottom:if y==0{.45pt}else{none}))
      show table:t2=>{let attrs=t2.fields();let children=attrs.remove("children");if children.any(c=>c.func()==table.footer){t2}else{table(..attrs,..children,table.footer(repeat:false,table.cell(colspan:n,inset:0pt,stroke:(top:.5pt),[])))}}
      
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let num=f.caption.counter.at(f.location()).first()
          let chap=counter(heading).at(f.location()).first()
          let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
          let prefix=""
          block(width:tw+2pt,above:0pt,below:0pt,fill:white,inset:(bottom:6pt),align(left,compact([Tabel #num (lanjutan)])))
        }else{[]}
        let gap=if continued{measure(cap,width:tw).height}else{0pt}
        block(width:if equal{tw*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{if continued{place(top+left,dx:-1pt,cap)};place(top+left,dy:gap,line(length:tw,stroke:.5pt))}
          if continued{v(gap,weak:false)}
          block(width:100%,inset:2pt,align(if head{center+top}else{left+top},c.body))
        })
      }
      f
    }else{f}
  }
  set math.equation(numbering:n=>[(#n)],supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  set enum(numbering:"1.a.")


  {
    show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:fs)
    show heading.where(level:1):set block(above:0pt,below:43.2pt,sticky:true)
    show heading.where(level:1):h=>upper(h)
    show heading.where(level:2):set heading(supplement:[Subbab])
    show heading.where(level:3):set heading(supplement:[Subbab])
    show heading.where(level:4):set heading(supplement:[Subbab])
    show heading.where(level:5):set heading(supplement:[Subbab])
    set heading(numbering:if numbered{(..ns)=>{let n=ns.pos();if n.len()==1{[#numbering("I",n.first()). ]}else{if n.len()<=4{numbering("1.1",..n)}else{numbering("a.",n.last())}}}}else{none},supplement:[Bab])
    let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
    let parts(content)={
      let nodes=if content.has("children"){content.children}else{(content,)}
      let groups=()
      let h=none
      let lead=()
      let payload=()
      let blank(n)=n in ([],[ ]) or n.func()==parbreak
      let positional=(context []).func()
      for e in nodes{
        if top(e){
          let k=payload.enumerate().filter(q=>not blank(q.last())).last(default:none)
          let marker=if k!=none and k.last().func()==positional{payload.slice(k.first())}else{()}
          if marker.len()>0{payload=payload.slice(0,k.first())}
          if h!=none or payload.any(x=>not blank(x)){groups.push((h,lead,payload));payload=()}
          else{payload=()}
          h=e
          lead=marker
        }else{payload.push(e)}
      }
      if h!=none or payload.len()>0{groups.push((h,lead,payload))}
      groups
    }
    for (i,(entry,lead,payload)) in parts(s("body")).enumerate(){
      if entry!=none{
        if i>0{oddnext()}
        metadata("chapter-start")
        v(3cm)
        lead.join()
        entry
      }
      payload.join()
    }
  }
  let separator(label)={
    oddnext()
    metadata("unnumbered")
    align(horizon+center,text(weight:"bold",label))
    counter(page).update(n=>n - 1)
    oddnext()
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    separator([DAFTAR PUSTAKA])
    metadata("chapter-start")
    front([DAFTAR PUSTAKA])
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:single,hanging-indent:10mm,entry-spacing:15.6pt)}else{compact(s("bib_manual"))}
  }
  if has(s("appendix")){
    separator([LAMPIRAN])
    metadata("appendix-start")
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("A",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{oddnext();metadata("chapter-start");set align(center);v(3cm);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
  
}
