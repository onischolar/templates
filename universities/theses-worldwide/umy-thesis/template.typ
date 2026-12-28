#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let level=g("degree_type",d:"S2")
  let work=if level=="S3"{"Disertasi"}else if level=="S2"{"Tesis"}else{"Skripsi"}
  let qualification=if level=="S3"{"Doktor"}else if level=="S2"{"Magister"}else{"Sarjana"}
  let ug=level=="S1"
  let phd=level=="S3"
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let id=if named{g("student_id")}else{""}
  let program=g("program")
  let year=g("year")
  let city=g("city",d:"Yogyakarta")
  let degree=if has(g("degree_name")){g("degree_name")}else{qualification}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let next()=pagebreak(weak:true)
  let spacing=15.6pt
  let single=1.8pt
  let pt()=n=>[#counter(heading).get().first().#n]
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:12.5mm,all:true))
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context{
    if not page-here("unnumbered"){
      if not main(){align(center,counter(page).display("i"))}
      else if phd or page-here("chapter-start"){align(center,counter(page).display("1"))}
    }
  }
  let header()=context if main() and not phd and not page-here("chapter-start"){align(right,counter(page).display("1"))}
  set page(width:if ug{21.5cm}else{21cm},height:if ug{29cm}else{29.7cm},margin:(left:4cm,right:3cm,top:4cm,bottom:3cm),numbering:"i",header:header(),footer:footer(),footer-descent:1.5cm,header-ascent:2.5cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let title-en=g("title_en")
  let logo()={
    let w=if phd{38mm}else if ug{45mm}else{55mm}
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:w,height:w,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(w)}
  }
  let faculty=if level=="S2"{"PROGRAM PASCASARJANA"}else{"FAKULTAS EKONOMI DAN BISNIS"}
  let program-name=if has(program){program}else if ug{"Manajemen"}else if phd{"Doktor Manajemen"}else{"Magister Manajemen"}
  let institution()=ctr([PROGRAM STUDI #upper(program-name)#linebreak()#faculty#linebreak()UNIVERSITAS MUHAMMADIYAH YOGYAKARTA#linebreak()#if phd{[TAHUN ]}#year],bold:true)
  let identity()=if named and has(names){ctr(if phd{[Disusun Oleh:]}else if ug{[Oleh]}else{[Disusun oleh:]},bold:not ug and not phd);ctr([#if phd{underline(upper(names))}else{upper(names)}#linebreak()#if phd{[NIM: ]}#id],bold:true)}
  let requirement()=if phd{ctr([Diajukan kepada Program Studi #program-name Fakultas Ekonomi dan Bisnis#linebreak()Universitas Muhammadiyah Yogyakarta untuk memenuhi Salah Satu Syarat#linebreak()Guna Memperoleh Gelar #degree])}
    else if ug{ctr([Diajukan Guna Memenuhi Persyaratan untuk Memperoleh Gelar#linebreak()#degree pada Fakultas Ekonomi dan Bisnis Program Studi #program-name#linebreak()Universitas Muhammadiyah Yogyakarta])}
    else{ctr([Diajukan Guna Memenuhi Persyaratan#linebreak()Untuk Memperoleh Gelar #degree])}
  let title-block()={
    ctr(upper(meta.title),bold:true)
    if not phd and has(title-en){v(5mm);ctr(if ug{upper(title-en)}else{emph(upper(title-en))},bold:true)}
  }
  let cover(inner:false)={
    if inner and level=="S2"{ctr([HALAMAN JUDUL],bold:true);v(4mm)}
    title-block()
    v(1fr)
    if phd{logo();v(1fr);ctr(upper(work),bold:true);v(1fr);identity();v(1fr);requirement()}
    else{if inner or not ug{ctr(upper(work),bold:true);requirement();v(1fr)};logo();v(1fr);identity()}
    v(1fr)
    institution()
  }
  counter(page).update(1)
  metadata("unnumbered")
  if phd{{show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN SAMPUL]}}
  cover()
  next()
  if ug{metadata("unnumbered")}
  {show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN JUDUL]}
  cover(inner:true)
  next()
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:spacing,sticky:true)
  show heading.where(level:2):set par(hanging-indent:7mm)
  let front(c)={
    show heading:set align(center)
    heading(level:1,numbering:none,outlined:true,c)
  }
  let sig(role,n)=compact({ctr(role);v(20mm);ctr(if has(n){[(#n)]}else{line(length:45mm)})})
  let fields(..kv)=compact(grid(columns:(39mm,3mm,1fr),align:left+top,row-gutter:3pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let advisor-ids=lines(g("advisor_id"))
  let examiners=if named{lines(g("committee"))}else{()}
  let sg(role,n,code:"")=compact({v(if phd{10mm}else{17mm});ctr(n);ctr(role);if has(code){ctr([NIDN: #code])}})
  let approval(exam:false)={
    let title=if phd{[LEMBAR PENGESAHAN]}else if exam{[HALAMAN PENGESAHAN DOSEN PENGUJI]}else{[HALAMAN PENGESAHAN DOSEN PEMBIMBING]}
    {show heading:_=>[];heading(level:1,numbering:none,outlined:true,title)}
    ctr(upper(work),bold:true)
    v(if phd{2mm}else{4mm})
    title-block()
    v(if phd{4mm}else{7mm})
    ctr([Diajukan oleh])
    ctr([#upper(names)#linebreak()#id],bold:true)
    if exam or phd{
      ctr([#work ini telah dipertahankan dan disahkan di depan Dewan Penguji#linebreak()Program Studi #program-name, Universitas Muhammadiyah Yogyakarta#linebreak()Tanggal #g("approval_date")])
      if phd and advisors.len()>0{
        grid(columns:(1fr,1fr),align:left+top,column-gutter:8mm,sg([Promotor],advisors.at(0,default:"")),sg([Ko-Promotor],advisors.at(1,default:"")))
      }
      if examiners.len()>0{
        if phd{
          for group in examiners.enumerate().chunks(2){
            grid(columns:(1fr,1fr),align:left+top,column-gutter:8mm,..group.map(((i,n))=>sg(if i==0{[Ketua Tim Penguji]}else{[Anggota Tim Penguji]},n)))
          }
        }else{
          sg([Ketua Tim Penguji],examiners.first())
          for group in examiners.slice(1).chunks(2){
            grid(columns:(1fr,1fr),align:left+top,column-gutter:8mm,..group.map(n=>sg([Anggota Tim Penguji],n)))
          }
        }
      }
      sg([Ketua Program Studi #program-name],g("program_head"))
      s("examination")
    }else{
      compact([Telah disetujui#linebreak()Dosen Pembimbing])
      for (i,n) in advisors.enumerate(){
        v(17mm)
        compact(grid(columns:(1fr,auto),align:left+top,column-gutter:5mm,[#underline(n)#linebreak()NIDN #advisor-ids.at(i,default:"")],[Tanggal: #g("approval_date")]))
      }
      s("approval")
    }
    if phd{parbreak();s("approval")}
    next()
  }
  if named{
    if advisors.len()>0 or has(s("approval")){approval()}
    if not phd and (examiners.len()>0 or has(s("examination"))){approval(exam:true)}
    if has(s("originality")) or has(id){
      front(if phd{[SURAT PERNYATAAN ORISINALITAS PENELITIAN]}else if ug{[PERNYATAAN]}else{[HALAMAN PERNYATAAN ORISINALITAS]})
      if level=="S2"{ctr([PERNYATAAN])}
      [Dengan ini saya,]
      fields(([Nama],names),([Nomor Mahasiswa],id),([Program Studi],program-name),([Judul #work],meta.title))
      if has(s("originality")){s("originality")}else{[Menyatakan bahwa #lower(work) ini adalah hasil karya saya sendiri. Kutipan serta sumber bahan yang digunakan dinyatakan dalam daftar pustaka. Pernyataan ini dibuat dengan sebenarnya.]}
      v(10mm)
      align(right,compact([#city, #g("approval_date")#v(20mm)Materai#v(5mm)#names]))
      next()
    }
    if not phd and has(s("biography")) {block(width:100%,above:6pt,below:6pt,[Riwayat hidup dicetak pada disertasi S3. Pilih jenjang tersebut.])}
    if phd and has(s("biography")){front([RIWAYAT HIDUP]);s("biography");next()}
    if has(s("motto")){front([HALAMAN MOTTO]);v(12mm);align(center,s("motto"));next()}
    if has(s("dedication")){front([HALAMAN PERSEMBAHAN]);s("dedication");next()}
    if has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");next()}
  }
  let summary(en:false)={
    let a=s(if en{"abstract-en"}else{"abstract"})
    if has(a){
      if en{{show heading:set text(style:"italic");front([ABSTRACT])}}else{front(if phd{[ABSTRAK]}else{[INTISARI]})}
      set par(leading:single,spacing:single,first-line-indent:(amount:12.5mm,all:true),justify:true)
      if en{emph(a)}else{a}
      parbreak()
      let k=if en{meta.keywords_en_list}else{meta.keywords_list}
      if k.len()>0{[#if en{[Keywords:]}else{[Kata Kunci:]} #k.join(if ug{": "}else{", "})]}
      next()
    }
  }
  if phd{summary();summary(en:true)}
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
    next()
  }
  let listing(label,target)=context if query(target).len()>0{front(label);compact({set par(leading:single,spacing:spacing);align(right,[Halaman]);show outline.entry:e=>{let x=e.element;let pre=e.prefix();block(width:100%,above:0pt,below:spacing,link(x.location(),grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:3pt,[#pre #e.body() #box(width:1fr,repeat[.])],e.page())))};outline(title:none,target:target)});next()}
  listing([DAFTAR TABEL],figure.where(kind:table,outlined:true))
  listing([DAFTAR GAMBAR],figure.where(kind:image,outlined:true))
  if has(s("symbols")){front([ARTI LAMBANG DAN SINGKATAN]);compact(s("symbols"));next()}
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  if not phd{summary();summary(en:true)}
  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:spacing)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    let num=numbering(c.numbering,..c.counter.get())
    let prefix=if ug{[#upper(c.supplement) #num.]}else{[#c.supplement #num]}
    let cap=if ug{[#strong(prefix)#linebreak()#if c.kind==table{strong(c.body)}else{c.body}]}else{[#prefix #c.body]}
    block(width:100%,sticky:c.position==top,align(center,compact(cap)))
  }
  show figure:set block(above:spacing,below:spacing)
  set table(align:left+top,stroke:.5pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption!=none and hd!=none and hd.func()==table.header{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=if ug{145mm}else{140mm}
      let tw=if equal{available}else{measure(t,width:available).width}
      set table(stroke:(x,y)=>(top:none,bottom:.5pt,left:.5pt,right:.5pt))
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let num=f.caption.counter.at(f.location()).first()
          let chap=counter(heading).at(f.location()).first()
          let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
          let prefix=if appendix{numbering("A",chap)}else{str(chap)}
          block(width:tw+2pt,above:0pt,below:0pt,fill:white,inset:(bottom:6pt),align(center,compact(strong([Lanjutan Tabel #prefix.#num]))))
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
  set math.equation(numbering:if ug{n=>[(#n)]}else{n=>[(#counter(heading).get().first().#n)]},supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:if ug{14pt}else{12pt})
    show heading.where(level:1):set block(above:0pt,below:spacing+if phd{55.2pt}else{23pt},sticky:true)
    show heading.where(level:1):h=>upper(h)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[BAB #numbering("I",n.first())#linebreak()]}else{numbering(("I","A.","1.","a.","1)","a)","(1)","(a)").at(calc.min(n.len()-1,7)),n.last())}},supplement:[Bab])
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
        if i>0{
          next()
        }
        metadata("chapter-start")
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        if not ug{counter(math.equation).update(0)}
        lead.join()
        entry
      }
      payload.join()
    }
  }
  if has(s("bibliography")){next();metadata("chapter-start");front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:12pt,leading:single,hanging-indent:12.7mm,entry-spacing:spacing)}
  if has(s("appendix")){
    next()
    metadata("appendix-start")

    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{next();metadata("chapter-start");set align(center);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
}
