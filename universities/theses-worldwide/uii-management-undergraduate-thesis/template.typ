#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let work="Skripsi"
  let qualification="Sarjana"
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let program="Manajemen"
  let year=g("year")
  let city=g("city",d:"Yogyakarta")
  let degree="Sarjana Strata-1"
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let next()=pagebreak(weak:true)
  let fs=12pt
  let spacing=15.6pt
  let single=1.8pt
  let pt()=n=>[#counter(heading).get().first().#n]
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:fs,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.5mm,all:true))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context if not page-here("unnumbered"){
    if not main(){align(center,counter(page).display("i"))}
    else if page-here("chapter-start"){align(center,counter(page).display("1"))}
  }
  let header()=context if main() and not page-here("chapter-start"){align(right,counter(page).display("1"))}
  set page(width:210mm,height:if g("paper_size",d:"A4")=="Quarto"{270mm}else{297mm},margin:(left:4cm,right:3cm,top:4cm,bottom:3cm),numbering:"i",header:header(),footer:footer(),footer-descent:1.5cm,header-ascent:1.5cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let faculty="FAKULTAS BISNIS DAN EKONOMIKA"
  let program-name="Manajemen"
  let concentration=g("concentration")
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:42mm,height:42mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(42mm)}
  }
  let title-block()=ctr(meta.title,bold:false,size:12pt)
  let fields(..kv)=compact(grid(columns:(39mm,3mm,1fr),align:left+top,row-gutter:3pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let identity()=fields(([Nama],names),([Nomor Mahasiswa],id),([Jurusan],program-name),([Bidang Konsentrasi],concentration))
  let cover(outer:false)={
    title-block()
    v(1fr)
    ctr([SKRIPSI],bold:true)
    if not outer{ctr([disusun dan diajukan untuk memenuhi syarat ujian akhir guna#linebreak()memperoleh gelar Sarjana Strata-1 di Jurusan Manajemen,#linebreak()Fakultas Bisnis dan Ekonomika, Universitas Islam Indonesia])}
    v(1fr)
    logo()
    v(1fr)
    ctr(if outer{[Ditulis oleh:]}else{[Oleh:]})
    identity()
    v(1fr)
    ctr([UNIVERSITAS ISLAM INDONESIA#linebreak()#faculty#linebreak()YOGYAKARTA#linebreak()#year],bold:true)
  }
  let oddnext()=next()
  counter(page).update(1)
  metadata("unnumbered")
  {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[Halaman Sampul Depan Skripsi]}
  cover(outer:true)
  next()
  metadata("unnumbered")
  {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[Halaman Judul Skripsi]}
  cover()
  next()
  show heading.where(level:1):set text(size:fs,weight:"bold")
  show heading.where(level:2):set text(size:fs,weight:"bold")
  show heading.where(level:3):set text(size:fs,weight:"bold")
  show heading.where(level:4):set text(size:fs,weight:"bold")
  show heading.where(level:5):set text(size:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:spacing,sticky:true)
  let front(c,listed:true)= {show heading:set align(center);heading(level:1,numbering:none,outlined:listed,c)}
  let examiners=if named{lines(g("committee"))}else{()}
  let original()={
    front([PERNYATAAN BEBAS PLAGIARISME])
    if has(s("originality")){s("originality")}else{[Dengan ini saya menyatakan bahwa skripsi ini merupakan hasil karya sendiri, kecuali sumber yang secara tertulis diacu dan disebutkan dalam daftar pustaka.]}
    v(1fr)
    ctr([Yogyakarta, #g("approval_date")#linebreak()Penulis,])
    v(18mm)
    ctr(names)
    v(1fr)
    next()
  }
  let approve(exam:false)={
    {show heading:_=>[];heading(level:1,numbering:none,outlined:true,if exam{[Halaman Pengesahan Ujian Skripsi]}else{[Halaman Pengesahan Skripsi]})}
    if exam{ctr([Telah dipertahankan/diujikan dan disahkan#linebreak()untuk memenuhi syarat guna memperoleh gelar#linebreak()Sarjana Strata-1 di Jurusan Manajemen, Fakultas Bisnis dan Ekonomika#linebreak()Universitas Islam Indonesia])}else{title-block()}
    v(10mm)
    identity()
    v(10mm)
    ctr([Yogyakarta, #g("approval_date")])
    ctr(if exam{[Disahkan oleh:]}else{[Telah disetujui dan disahkan oleh#linebreak()Dosen Pembimbing,]})
    if exam{
      compact(grid(columns:(42mm,3mm,1fr,auto),align:left+top,row-gutter:9pt,..examiners.enumerate().map(((i,n))=>([Penguji #(i+1)],[:],n,[.......])).flatten()))
      s("examination")
      v(10mm)
      ctr([Mengetahui#linebreak()Dekan Fakultas Bisnis dan Ekonomika#linebreak()Universitas Islam Indonesia])
      v(15mm)
      ctr(g("director"))
    }else{
      s("approval")
      for n in advisors{v(12mm);ctr(n)}
    }
    next()
  }
  if named{
    if has(s("originality")) or has(id){original()}
    if advisors.len()>0 or has(s("approval")){approve()}
    if examiners.len()>0 or has(s("examination")){approve(exam:true)}
    if has(s("dedication")){front([PERSEMBAHAN]);v(12mm);align(center,s("dedication"));next()}
    if has(s("motto")){front([MOTTO]);v(12mm);align(center,s("motto"));next()}
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if en{[ABSTRACT]}else{[ABSTRAK]})
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
      a
      parbreak()
      v(single+fs)
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata Kunci:]} #k.join(", ")]}
      next()
    }
  }
  summary()
  summary(en:true)
  if named and has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");align(right,[Penulis]);next()}
  context if query(heading.where(outlined:true)).len()>1 {
    front([DAFTAR ISI])
    compact({
      set par(leading:spacing,spacing:spacing)
      show outline.entry:e=>{
        let x=e.element
        let prefix=if x.numbering==none{[]}else if e.level==1 and x.supplement==[Bab]{[BAB #numbering("I",counter(heading).at(x.location()).first()) ]}else{[#e.prefix() ]}
        block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#h((e.level - 1)*4mm)#prefix#if e.level==1 and x.supplement==[Bab]{upper(e.body())}else{e.body()} #box(width:1fr,repeat[.])],e.page())))
      }
      align(right,[Halaman])
      outline(title:none,depth:3)
    })
    oddnext()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:spacing);align(right,[Halaman]);show outline.entry:e=>{let x=e.element;let pre=e.prefix();block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#pre #e.body() #box(width:1fr,repeat[.])],e.page())))};outline(title:none,target:target)});oddnext()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  

  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:single)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    let num=numbering(c.numbering,..c.counter.get())
    let cap=[#c.supplement #num.#linebreak()#c.body]
    block(width:100%,sticky:c.position==top,align(center,{set par(first-line-indent:0pt,leading:single,spacing:single,justify:false);text(size:fs,cap)}))
  }
  show figure:set block(above:spacing,below:spacing)
  show figure.caption.where(kind: table): it => block(width: 100%, above: 0pt, below: 0pt, sticky: true, inset: (bottom: 4pt), it)
  set table(align:left+top,stroke:.45pt)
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
      set table(stroke:(x,y)=>(top:if y==0{none}else{.45pt},bottom:.45pt,left:.45pt,right:.45pt))
      
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let num=f.caption.counter.at(f.location()).first()
          let chap=counter(heading).at(f.location()).first()
          let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
          let prefix=if appendix{numbering("A",chap)+"."}else{str(chap)+"."}
          block(width:tw+2pt,above:0pt,below:0pt,fill:white,inset:(bottom:6pt),align(center,compact([Tabel #prefix#num (lanjutan)])))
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
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:fs)
    show heading.where(level:1):set block(above:0pt,below:spacing,sticky:true)
    show heading.where(level:1):h=>upper(h)
    
    show heading.where(level:2):set heading(supplement:[Subbab])
    show heading.where(level:3):set heading(supplement:[Subbab])
    show heading.where(level:4):set heading(supplement:[Subbab])
    show heading.where(level:5):set heading(supplement:[Subbab])
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{if n.len()<=4{numbering("1.1",..n)}else{numbering("(1)",n.last())}}},supplement:[Bab])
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
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        lead.join()
        entry
      }
      payload.join()
    }
  }
  if has(s("bibliography")){oddnext();metadata("chapter-start");front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:fs,leading:single,hanging-indent:10mm,entry-spacing:spacing)}
  
  if has(s("appendix")){
    oddnext()
    metadata("appendix-start")

    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{oddnext();metadata("chapter-start");set align(center);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
  
}
