#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("degree_type",d:"S2")
  let book=mode in ("S2-book","S3-book")
  let level=mode.split("-").first()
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
  let degree=if has(g("degree_name")){g("degree_name")}else if ug{"Sarjana Pendidikan (S.Pd.)"}else if phd{"Doktor dalam Studi Islam"}else{"Master of Arts (M.A.)"}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let next()=pagebreak(weak:true)
  let fs=if phd and book{11.5pt}else{12pt}
  let spacing=if not book{15.6pt}else if phd{fs*(1.15*1.15-1)}else{fs*(1.15*1.2-1)}
  let single=fs*.15
  let pt()=if phd{n=>[#numbering("I",counter(heading).get().first()).#n]}else{n=>str(n)}
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:fs,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:if phd and book{6mm}else if phd{14mm}else{12.7mm},all:not phd))
  set footnote.entry(separator:line(length:30%),indent:0pt)
  show footnote.entry:set text(size:if phd and book{9.5pt}else{10pt})
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let footer()=context{
    if not page-here("unnumbered"){
      if not main(){if ug{align(right,counter(page).display("i"))}else{align(center,counter(page).display("i"))}}
      else if ug{align(right,counter(page).display("1"))}
      else if phd and page-here("chapter-start"){align(center,counter(page).display("1"))}
    }
  }
  let header()=context if main() and not ug and not page-here("chapter-start"){
    if phd and book{
      let chapter=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page()).last(default:none)
      let name=if chapter==none{[]}else{chapter.body}
      let number=counter(page).display("1")
      set text(size:9pt)
      if calc.odd(here().page()){grid(columns:(1fr,auto),align:(left,right),name,number)}else{grid(columns:(auto,1fr),align:(left,right),number,name)}
    }else{align(right,counter(page).display("1"))}
  }
  set page(width:if book{if phd{153mm}else{150mm}}else if ug{210mm}else{215mm},height:if book{230mm}else{297mm},margin:if book{if phd{2cm}else{(top:1.2cm,bottom:1.2cm,left:1cm,right:1cm)}}else{(left:4cm,right:3cm,top:4cm,bottom:3cm)},numbering:"i",header:header(),footer:footer(),footer-descent:if book{5mm}else{1cm},header-ascent:if book{5mm}else{1.5cm})
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let title-en=g("title_en")
  let faculty=if ug{"FAKULTAS ILMU TARBIYAH DAN KEGURUAN"}else{"PASCASARJANA"}
  let program-name=if has(program){program}else if ug{"Pendidikan Agama Islam"}else if phd{"Studi Islam"}else{"Interdisciplinary Islamic Studies"}
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:38mm,height:38mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(38mm)}
  }
  let title-block()=ctr(upper(meta.title),bold:true,size:if ug{14pt}else{14pt})
  let cover(outer:false)={
    if outer and book{
      if has(s("cover-art")){show figure:set figure(numbering:none,outlined:false);show figure:f=>f.body;s("cover-art")}
      v(1fr)
      title-block()
      v(1fr)
      if named{ctr(names,bold:true)}
      v(1fr)
      if not phd{ctr([Program Magister Pascasarjana UIN Sunan Kalijaga Yogyakarta])}
      ctr(year)
    }else{
      if phd and not book{align(right,box(stroke:.5pt,inset:5pt,[Naskah Ujian #g("exam_stage",d:"Tertutup")]))}
      title-block()
      v(1fr)
      logo()
      v(1fr)
      if ug{
        ctr([SKRIPSI],bold:true)
        ctr([Diajukan kepada Fakultas Ilmu Tarbiyah dan Keguruan#linebreak()Universitas Islam Negeri Sunan Kalijaga Yogyakarta#linebreak()untuk Memenuhi Sebagian Syarat Memperoleh Gelar#linebreak()#degree])
      }
      if named and has(names){ctr(if ug{[Disusun oleh:]}else{[Oleh:]});ctr([#names#if has(id){[#linebreak()NIM: #id]}],bold:true)}
      if not ug{
        ctr(if phd{[DISERTASI]}else{[TESIS]},bold:true)
        ctr([Diajukan kepada Pascasarjana UIN Sunan Kalijaga#linebreak()untuk Memenuhi Salah Satu Syarat Guna Memperoleh Gelar #degree])
        if not phd{ctr([Program Studi #program-name#if has(g("concentration")){[#linebreak()Konsentrasi #g("concentration")]}])}
      }
      v(1fr)
      if ug{ctr([PROGRAM STUDI #upper(program-name)#linebreak()#faculty#linebreak()UNIVERSITAS ISLAM NEGERI SUNAN KALIJAGA],bold:true)}
      ctr([YOGYAKARTA#linebreak()#year],bold:true)
    }
  }
  let oddnext()=next()
  metadata("unnumbered")
  cover(outer:true)
  next()
  if not ug{metadata("unnumbered");counter(page).update(1);{show heading:_=>[];heading(level:1,numbering:none,outlined:true)[HALAMAN JUDUL]};cover();next()}else{counter(page).update(2)}
  show heading.where(level:1):set text(size:fs,weight:"bold")
  show heading.where(level:2):set text(size:fs,weight:"bold")
  show heading.where(level:3):set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:spacing,sticky:true)
  let front(c,listed:true)= {show heading:set align(center);heading(level:1,numbering:none,outlined:listed,c)}
  let fields(..kv)=compact(grid(columns:(26mm,3mm,1fr),align:left+top,row-gutter:3pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let examiners=if named{lines(g("committee"))}else{()}
  let original(plag:false)={
    front(if plag{[PERNYATAAN BEBAS PLAGIARISME]}else if ug{[SURAT PERNYATAAN KEASLIAN]}else if phd{[PERNYATAAN KEASLIAN DAN BEBAS PLAGIARISME]}else{[PERNYATAAN KEASLIAN]})
    [Yang bertanda tangan di bawah ini:]
    fields(([Nama],names),([NIM],id),([Jenjang],qualification),([Program Studi],program-name),([Konsentrasi],g("concentration")))
    let content=s(if plag{"plagiarism"}else{"originality"})
    if has(content){content}else{[Menyatakan bahwa #lower(work) ini adalah karya saya sendiri dan bebas plagiarisme.]}
    v(8mm)
    align(right,compact([Yogyakarta, #g("approval_date")#linebreak()Yang menyatakan,#v(12mm)Meterai dan tanda tangan#v(5mm)#names]))
    next()
  }
  let exam-page()={
    front(if phd{[TIM PENGUJI]}else{[PENGESAHAN TUGAS AKHIR]})
    title-block()
    fields(([Nama],names),([NIM],id),([Program Studi],program-name),([Tanggal Ujian],g("approval_date")))
    if has(s("examination")){s("examination")}
    for (i,n) in examiners.enumerate(){compact([#(i+1). #n]);v(7mm)}
    if has(g("director")){align(right,compact([#g("director")]))}
    next()
  }
  let approval()={
    front(if ug{[SURAT PERSETUJUAN SKRIPSI]}else if phd{[PENGESAHAN PROMOTOR]}else{[NOTA DINAS PEMBIMBING]})
    if ug{compact([Hal: Skripsi Saudara/i #names#linebreak()Kepada Yth. Dekan Fakultas Ilmu Tarbiyah dan Keguruan#linebreak()UIN Sunan Kalijaga Yogyakarta]);parbreak()}
    [Setelah membaca dan memeriksa #lower(work), dengan ini kami menyatakan bahwa naskah berikut telah memenuhi persyaratan untuk diajukan dalam ujian.]
    fields(([Nama],names),([NIM],id),([Program Studi],program-name),([Judul #work],meta.title))
    if has(s("approval")){s("approval")}
    for (i,n) in advisors.enumerate(){align(right,compact([Yogyakarta, #g("approval_date")#linebreak()#if phd{[Promotor]}else{[Pembimbing]} #(i+1)#v(12mm)#n]))}
    next()
  }
  if named{
    if has(s("originality")) or has(id){original()}
    if level=="S2" and (has(s("plagiarism")) or has(id)){original(plag:true)}
    if phd and book and has(s("rector-approval")){front([PENGESAHAN REKTOR]);s("rector-approval");next()}
    if not ug and (examiners.len()>0 or has(s("examination"))) and (not phd or book){exam-page()}
    if advisors.len()>0 or has(s("approval")){approval()}
    if ug and (examiners.len()>0 or has(s("examination"))){exam-page()}
    if not phd and has(s("nota-dinas")) {block(width:100%,above:6pt,below:6pt,[Nota dinas khusus ini dicetak pada disertasi S3. Pilih jenjang doktor.])}
    if phd and has(s("nota-dinas")){front([NOTA DINAS]);s("nota-dinas");next()}
    if not ug and (has(s("motto")) or has(s("dedication"))) {block(width:100%,above:6pt,below:6pt,[Halaman motto dan persembahan dicetak pada skripsi S1. Pilih jenjang S1.])}
    if ug and has(s("motto")){front([HALAMAN MOTTO]);v(12mm);align(center,s("motto"));next()}
    if ug and has(s("dedication")){front([HALAMAN PERSEMBAHAN]);v(12mm);align(center,s("dedication"));next()}
  }
  let summary(en:false,ar:false)={
    let a=s(if ar{"abstract-ar"}else if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if en{[ABSTRACT]}else if ar{[#set text(lang:"ar");الملخص]}else{[ABSTRAK]},listed:true)
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
      if named and has(names){[#names. #strong(if ar and has(g("title_ar")){g("title_ar")}else if en and has(title-en){title-en}else{meta.title}). #(work,faculty,year).filter(has).join(", ").]}
      else{strong(if ar and has(g("title_ar")){g("title_ar")}else if en and has(title-en){title-en}else{meta.title})}
      parbreak()
      if ar{set text(lang:"ar",dir:rtl,top-edge:"bounds",bottom-edge:"bounds");a;parbreak();if has(g("keywords_ar")){[الكلمات المفتاحية: #g("keywords_ar")]}}else{
        a
        parbreak()
        let k=if en{meta.keywords_en_list}else{meta.keywords_list}
        if k.len()>0{[#if en{[Keywords:]}else{[Kata Kunci:]} #k.join(", ")]}
      }
      oddnext()
    }
  }
  if named and not book and has(s("cover-art")) {block(width:100%,above:6pt,below:6pt,[Ilustrasi sampul luar dicetak pada format buku. Pilih Tesis atau Disertasi versi buku.])}
  summary()
  if not (phd and book) and (has(s("abstract-ar")) or has(s("abstract-en"))) {block(width:100%,above:6pt,below:6pt,[Abstrak bahasa Inggris dan Arab dicetak pada disertasi S3 versi buku. Pilih format tersebut.])}
  if phd and book{summary(ar:true);summary(en:true)}
  if not ug and has(s("transliteration")){front([PEDOMAN TRANSLITERASI]);if not phd {text(font:("Times New Arabic",)+latin-serif,s("transliteration"))}else{s("transliteration")};next()}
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
  if has(s("symbols")){front([DAFTAR LAMBANG]);compact(s("symbols"));oddnext()}
  listing([DAFTAR LAMPIRAN],heading.where(supplement:[Lampiran]))
  if ug and has(s("transliteration")){front([PEDOMAN TRANSLITERASI]);if not phd {text(font:("Times New Arabic",)+latin-serif,s("transliteration"))}else{s("transliteration")};next()}

  // Keep vocalized Arabic quotations clear inside compact Indonesian book layouts.
  show regex("[\\p{Arabic}][\\p{Arabic}\\p{M}\\u{200C}\\u{200D} ]*"): it => text(top-edge:"bounds",bottom-edge:"bounds",it)
  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:if ug{single}else{spacing})
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:if phd{top}else{bottom},separator:[ ])
  show figure.where(kind:table):set figure.caption(position:if level=="S2"{bottom}else{top},separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show figure.where(kind:table):set figure.caption(position:if level=="S2"{bottom}else{top})
  show figure.caption:c=>context{
    let num=numbering(c.numbering,..c.counter.get())
    let cap=[#c.supplement #num#if ug{[.]} #c.body]
    block(width:100%,sticky:c.position==top,align(center,{set par(first-line-indent:0pt,leading:if ug and c.position==bottom{8.7pt}else{single},spacing:single,justify:false);text(size:fs,cap)}))
  }
  show figure:set block(above:spacing,below:spacing)
  set table(align:left+top)
  show table.cell:set text(size:fs)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none or p.body.func()!=table or f.caption==none{return f}
    let t=p.body
    let children=t.children
    let hd=children.first(default:none)
    if hd==none or hd.func()!=table.header{return f}
    let n=t.columns.len()
    let equal=t.columns.all(x=>x==auto)
    let available=if book{if phd{113mm}else{130mm}}else if ug{140mm}else{145mm}
    let opts=t.fields()
    let _=opts.remove("children")
    if equal{opts.insert("columns",(1fr,)*n)}
    opts.insert("inset",0pt)
    opts.insert("align",(_,y)=>if y<=1{center+top}else{left+top})
    opts.insert("stroke",(_,y)=>if y==1{(top:.5pt,bottom:.5pt)}else{none})
    let cap=context{
      if here().page()>f.location().page(){
        let num=f.caption.counter.at(f.location()).first()
        let chap=counter(heading).at(f.location()).first()
        let appendix=query(metadata.where(value:"appendix-start")).any(m=>m.location().page()<=f.location().page())
        let prefix=if appendix{numbering("A",chap)+"."}else if phd{numbering("I",chap)+"."}else{""}
        block(width:100%,above:0pt,below:0pt,inset:(bottom:6pt),align(center,compact([Tabel #prefix#num (lanjutan)])))
      }
    }
    let new-header=table.header(table.cell(colspan:n,inset:0pt,stroke:none,cap),..hd.children)
    let rest=children.slice(1)
    let closing=block(height:4pt)
    let rows=if children.any(c=>c.func()==table.footer){rest}else{rest+(table.footer(repeat:false,table.cell(colspan:n,inset:0pt,stroke:(top:.5pt),closing)),)}
    show table.cell:c=>if c.y==0 or c.body==closing{c.body}else{block(width:100%,inset:2pt,align(if c.y==1{center+top}else{left+top},c.body))}
    block(width:100%,breakable:true,[
      #if p.above{p.captions;v(f.gap,weak:true)}
      #align(center,table(..opts,new-header,..rows))
      #if not p.above{v(f.gap,weak:true);p.captions}
      #if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
      #p.footnotes
    ])
  }
  set math.equation(numbering:n=>[(#n)],supplement:[Persamaan])
  show quote.where(block:true):set par(leading:single,spacing:single)
  {
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(size:fs)
    show heading.where(level:1):set block(above:0pt,below:spacing,sticky:true)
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
        if i>0{oddnext()}
        metadata("chapter-start")
        if phd{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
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
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n],outlined:not ug)
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Lampiran #numbering("1",ns.pos().last())]}else{numbering("1.1",..ns.pos())},supplement:[Lampiran])
    show heading.where(level:1):h=>{oddnext();metadata("chapter-start");set align(center);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if children.any(top){let i=children.position(top);let prefix=children.slice(0,i);if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};children.at(i);prefix.join();children.slice(i+1).join()}else{heading(level:1)[Data tambahan];a}
  }
  if named and has(s("vita")){next();metadata("chapter-start");front([DAFTAR RIWAYAT HIDUP]);compact(s("vita"))}
}
