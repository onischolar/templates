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
  let city=g("city",d:"Jakarta")
  let degree=if has(g("degree_name")){g("degree_name")}else{qualification}
  let lines(x)=if has(x){x.split("\n").filter(has)}else{()}
  let advisors=if named{lines(g("advisor"))}else{()}
  let next()=pagebreak(weak:true)
  let fs=if ug{12pt}else{11pt}
  let spacing=if ug{8.7pt}else{1.65pt}
  let single=fs*.15
  let pt()=if ug{n=>[#counter(heading).get().first().#n]}else{n=>str(n)}
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:fs,lang:"id",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:spacing,spacing:spacing,justify:true,first-line-indent:(amount:if ug{12.5mm}else{10mm},all:true))
  set footnote.entry(separator:line(length:30%),indent:0pt)
  show footnote.entry:set text(size:if ug{10pt}else{9pt})
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  let page-here(marker)=query(metadata.where(value:marker)).any(m=>m.location().page()==here().page())
  let main()=query(metadata.where(value:"main-start")).any(m=>m.location().page()<=here().page())
  let blank()=not ug and calc.even(here().page()) and query(metadata.where(value:"odd-gap")).any(m=>m.location().page()+1==here().page()) and query(metadata.where(value:"odd-start")).any(m=>m.location().page()==here().page()+1)
  let footer()=context{
    if not page-here("unnumbered") and not blank(){
      if not main(){align(center,counter(page).display("i"))}
      else if page-here("chapter-start"){align(center,counter(page).display("1"))}
      else if not ug{align(if calc.odd(here().page()){right}else{left},counter(page).display("1"))}
    }
  }
  let header()=context if ug and main() and not page-here("chapter-start"){align(right,counter(page).display("1"))}
  set page(width:if ug{215mm}else{176mm},height:if ug{297mm}else{250mm},margin:if ug{(left:4cm,right:3cm,top:4cm,bottom:3cm)}else{2.5cm},numbering:"i",header:header(),footer:footer(),footer-descent:1cm,header-ascent:1.5cm)
  let compact(c)={set par(leading:single,spacing:single,first-line-indent:0pt,justify:false);c}
  let ctr(c,bold:false,size:12pt)=block(width:100%,align(center,compact(text(size:size,weight:if bold{"bold"}else{"regular"},c))))
  let title-en=g("title_en")
  let faculty=if ug{"FAKULTAS ILMU TARBIYAH DAN KEGURUAN"}else{"SEKOLAH PASCASARJANA"}
  let program-name=if has(program){program}else if ug{"Pendidikan Agama Islam"}else{"Pengkajian Islam"}
  let logo()={
    if has(s("cover-logo")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:35mm,height:35mm,fit:"contain")
      align(center,s("cover-logo"))
    }else{v(35mm)}
  }
  let title-block()=ctr(upper(meta.title),bold:true,size:if ug{16pt}else{14pt})
  let cover(outer:false)={
    if outer and not ug and has(s("cover-art")){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      s("cover-art")
    }
    title-block()
    v(1fr)
    ctr(if ug{[#work#linebreak()Diajukan kepada Fakultas Ilmu Tarbiyah dan Keguruan#linebreak()untuk Memenuhi Salah Satu Syarat Mencapai Gelar #degree]}else{[#work Diajukan untuk Memenuhi Persyaratan Memperoleh Gelar #degree]})
    if ug{logo()}
    v(1fr)
    if named and has(names){ctr([Oleh:]);ctr([#names#if has(id){[#linebreak()NIM: #id]}],bold:true)}
    if not ug and advisors.len()>0{ctr([Pembimbing/Promotor:#linebreak()#advisors.join(linebreak())])}
    if not ug{logo()}
    v(1fr)
    ctr([PROGRAM STUDI #upper(program-name)#linebreak()#faculty#linebreak()UNIVERSITAS ISLAM NEGERI SYARIF HIDAYATULLAH JAKARTA#linebreak()#if not ug and has(g("year_hijri")){[#g("year_hijri") / ]}#year],bold:true)
  }
  let oddnext()={if ug{next()}else{metadata("odd-gap");pagebreak(to:"odd",weak:true);metadata("odd-start")}}
  metadata("unnumbered")
  cover(outer:true)
  next()
  metadata("unnumbered")
  counter(page).update(1)
  cover()
  next()
  if not ug{counter(page).update(3)}
  show heading.where(level:1):set text(size:if ug{14pt}else{fs},weight:"bold")
  show heading.where(level:2):set text(size:if ug{14pt}else{fs},weight:"bold")
  show heading.where(level:3):set text(size:fs,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show heading:set block(above:spacing,below:spacing,sticky:true)
  let front(c,listed:true)= {show heading:set align(center);heading(level:1,numbering:none,outlined:listed,c)}
  let fields(..kv)=compact(grid(columns:(26mm,3mm,1fr),align:left+top,row-gutter:3pt,..kv.pos().map(x=>(x.first(),[:],x.last())).flatten()))
  let examiners=if named{lines(g("committee"))}else{()}
  let original()={
    front(if ug{[SURAT PERNYATAAN KARYA ILMIAH]}else{[LEMBAR PERNYATAAN]},listed:ug)
    [Saya yang bertanda tangan di bawah ini,]
    fields(([Nama],names),([NIM],id),([Program Studi],program-name),([Judul],meta.title))
    if has(s("originality")){s("originality")}else{[Menyatakan bahwa #lower(work) ini adalah karya saya sendiri dan bebas plagiarisme.]}
    v(12mm)
    align(right,compact([Jakarta, #g("approval_date")#linebreak()Yang membuat pernyataan,#v(12mm)Meterai#v(5mm)#names]))
    oddnext()
  }
  let approval(exam:false)={
    front(if exam{if ug{[LEMBAR PENGESAHAN]}else{[PENGESAHAN / PERSETUJUAN HASIL UJIAN #if phd{[PROMOSI DOKTOR]}else{[TESIS]}]}}else{if ug{[LEMBAR PENGESAHAN PEMBIMBING SKRIPSI]}else{[LEMBAR PERSETUJUAN PEMBIMBING]}},listed:ug)
    [#work yang berjudul #meta.title, oleh #names, NIM #id, telah #if exam{[dipertahankan]}else{[disetujui]} pada #g("approval_date").]
    if exam{s("examination")}else{s("approval")}
    v(8mm)
    let people=if exam{examiners}else{advisors}
    if ug and not exam{
      align(right,[Jakarta, #g("approval_date")])
      ctr([Yang mengesahkan,])
      grid(columns:(1fr,1fr),column-gutter:10mm,row-gutter:5mm,align:center+top,..people.enumerate().map(((i,n))=>[Pembimbing #numbering("I",i+1)#v(15mm)#n]))
    }else if not ug and exam{
      compact([Tim Penguji:])
      table(columns:(8mm,1fr,27mm,20mm),align:left+top,inset:(x:2.5pt,y:8pt),stroke:.45pt,table.header([*No.*],[*Nama dan Jabatan*],[*Tanda Tangan*],[*Tanggal*]),..range(calc.max(6,people.len())).map(i=>([#(i+1).],people.at(i,default:""),[],[])).flatten())
    }else{
      compact(grid(columns:(8mm,1fr,27mm,20mm),align:left+top,row-gutter:11mm,[No.],[Nama dan Jabatan],[Tanda Tangan],[Tanggal],..people.enumerate().map(((i,n))=>([#(i+1).],n,[................],[.............])).flatten()))
    }
    oddnext()
  }
  if not ug and named and has(s("acknowledgements")){
    metadata("odd-start")
    counter(page).update(3)
    front([KATA PENGANTAR]);s("acknowledgements");oddnext()
  }
  if named{
    if has(s("originality")) or has(id){original()}
    if not ug and has(s("plagiarism")){front([LEMBAR PENGECEKAN PLAGIARISME],listed:false);s("plagiarism");oddnext()}
    if advisors.len()>0 or has(s("approval")){approval()}
    if examiners.len()>0 or has(s("examination")){approval(exam:true)}
  }
  let summary(en:false,ar:false)={
    let a=s(if ar{"abstract-ar"}else if en{"abstract-en"}else{"abstract"})
    if has(a){
      front(if en{[ABSTRACT]}else if ar{[#set text(font:("Traditional Arabic",)+latin-serif,lang:"ar");الملخص]}else{[ABSTRAK]},listed:ug)
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
      if named and has(names){[#names. #strong(if ar and has(g("title_ar")){text(font:("Traditional Arabic",)+latin-serif,lang:"ar",g("title_ar"))}else if en and has(title-en){title-en}else{meta.title}). #(work,faculty,year).filter(has).join(", ").]}
      else{strong(if ar and has(g("title_ar")){text(font:("Traditional Arabic",)+latin-serif,lang:"ar",g("title_ar"))}else if en and has(title-en){title-en}else{meta.title})}
      parbreak()
      if ar{set text(font:("Traditional Arabic",)+latin-serif,lang:"ar",dir:rtl,top-edge:"bounds",bottom-edge:"bounds");a;parbreak();if has(g("keywords_ar")){[الكلمات المفتاحية: #g("keywords_ar")]}}else{
        a
        parbreak()
        let k=if en{meta.keywords_en_list}else{meta.keywords_list}
        if k.len()>0{[#if en{[Keywords:]}else{[Kata Kunci:]} #k.join(", ")]}
      }
      oddnext()
    }
  }
  summary()
  if not ug{summary(ar:true)}
  summary(en:true)
  if ug and named and has(s("acknowledgements")){front([KATA PENGANTAR]);s("acknowledgements");align(right,[Penulis]);next()}
  if not ug and has(s("transliteration")){front([PEDOMAN TRANSLITERASI],listed:false);s("transliteration");oddnext()}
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

  show regex("[\\p{Arabic}][\\p{Arabic}\\p{M}\\u{200C}\\u{200D} ]*"): it => if not ug {text(font:("Traditional Arabic",)+latin-serif,top-edge:"bounds",bottom-edge:"bounds",it)}else{it}
  set page(numbering:"1")
  counter(page).update(1)
  metadata("main-start")
  metadata("chapter-start")
  counter(heading).update(0)
  set figure(numbering:pt(),gap:spacing)
  show figure.where(kind:image):set figure(supplement:[Gambar])
  show figure.where(kind:table):set figure(supplement:[Tabel])
  show figure.where(kind:image):set figure.caption(position:if ug{bottom}else{top},separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    let num=numbering(c.numbering,..c.counter.get())
    let cap=[#c.supplement #num. #c.body]
    block(width:100%,sticky:c.position==top,align(center,compact(text(size:if ug{12pt}else{10pt},cap))))
  }
  show figure:set block(above:spacing,below:spacing)
  show figure.caption.where(kind: table): it => block(width: 100%, above: 0pt, below: 0pt, sticky: true, inset: (bottom: 4pt), it)
  set table(align:left+top)
  show table.cell:set text(size:if ug{12pt}else{10pt})
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none or p.body.func()!=table or f.caption==none{return f}
    let t=p.body
    let children=t.children
    let hd=children.first(default:none)
    if hd==none or hd.func()!=table.header{return f}
    let n=t.columns.len()
    let equal=t.columns.all(x=>x==auto)
    let available=if ug{145mm}else{126mm}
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
        let prefix=if appendix{numbering("A",chap)+"."}else if ug{str(chap)+"."}else{""}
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
    show heading.where(level:1):set text(size:if ug{14pt}else{fs})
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
        if ug{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
        if not ug{counter(footnote).update(0)}
        lead.join()
        entry
      }
      payload.join()
    }
  }
  if has(s("bibliography")){oddnext();metadata("chapter-start");front([DAFTAR PUSTAKA]);render-bib(s("bibliography"),size:fs,leading:single,hanging-indent:10mm,entry-spacing:spacing)}
  for (key,label) in (("glossary",[GLOSARIUM]),("index",[INDEKS]),("vita",[BIODATA PENULIS])){if has(s(key)) and (key!="vita" or named){oddnext();metadata("chapter-start");front(label);compact(s(key))}}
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
