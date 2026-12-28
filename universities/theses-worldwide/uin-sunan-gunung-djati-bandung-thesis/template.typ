#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default,render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let ar=meta.lang_code=="ar"
  let face(lang)=if lang=="ar"{("DecoType Naskh",)+latin-serif}else{latin-serif}
  let en=meta.lang_code=="en"
  let tr(id,eng,arab)=if ar{arab}else if en{eng}else{id}
  let s(k)=slots.at(k,default:[])
  let p(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ])
  let dash(x)=if has(x){x}else{[–]}
  let author=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=p("degree",default:"master")=="doctoral"
  let work=if phd{"DISERTASI"}else{"TESIS"}
  let qualification=if phd{"Doktor"}else{"Magister"}
  let lead=if ar{8pt}else{6pt}
  let sz=if ar{16pt}else{12pt}
  let abjad-letters=("ا","ب","ج","د","ه","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
  let abjad(..ns)={let n=ns.pos().first();if n<=abjad-letters.len(){abjad-letters.at(calc.max(0,n - 1))}else{numbering("1",n)}}
  let ordinals=("الأول","الثاني","الثالث","الرابع","الخامس","السادس","السابع","الثامن","التاسع","العاشر")
  let chapter(n)=if ar{[الباب #if n<=ordinals.len(){ordinals.at(n - 1)}else{str(n)}]}else{[#tr("BAB","CHAPTER","الباب") #numbering("I",n)]}
  let local(lang,body)={
    set text(font:face(lang),lang:lang,dir:if lang=="ar"{rtl}else{ltr})
    body
  }
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:face(meta.lang_code),lang:meta.lang_code,dir:if ar{rtl}else{ltr},size:sz,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",binding:if ar{right}else{left},margin:(left:45mm,right:30mm,top:30mm,bottom:30mm),numbering:none)
  set par(first-line-indent:(amount:15mm,all:true),leading:lead,spacing:lead,justify:true)
  let linebox(body,size:12pt,weight:"regular",where:center)=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(where,text(size:size,weight:weight,body))
  })
  let title-for(code)=if code==meta.lang_code{meta.title}else{p("title_"+code)}
  let cover()={
    set text(font:latin-serif,lang:"id",dir:ltr,size:12pt)
    for (lang,caption) in (("id","Bahasa Indonesia"),("en","Bahasa Inggris"),("ar","Bahasa Arab")){
      linebox(local(lang,upper(dash(title-for(lang)))),size:if lang=="ar"{16pt}else{12pt},weight:"bold")
      linebox([(#caption)])
      v(13pt)
    }
    v(15pt)
    linebox(work,weight:"bold")
    if phd{
      linebox([Diajukan untuk Memperoleh Gelar Doktor #dash(p("qualification")) dengan Wibawa Rektor sesuai Keputusan Senat Komisi A Guru Besar Universitas])
      linebox([Dipertahankan pada Tanggal #dash(p("defense_date"))])
    }else{
      linebox([Diajukan sebagai Salah Satu Syarat Memperoleh gelar Magister #dash(p("qualification")) pada Program Studi #dash(p("program"))])
    }
    v(20pt)
    linebox([Oleh:])
    linebox(dash(author),weight:"bold")
    linebox([NIM #dash(p("student_id"))])
    v(1fr)
    if has(s("logo")){
      {
        show image:set image(alt:"UIN Sunan Gunung Djati Bandung")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>{
          let parts=oni-parts(it)
          if parts==none{it}else{parts.body}
        }
        align(center,s("logo"))
      }
    }
    v(1fr)
    linebox([PASCASARJANA],weight:"bold")
    linebox([UIN SUNAN GUNUNG DJATI BANDUNG],weight:"bold")
    linebox([Bandung #dash(p("year"))])
  }
  cover()
  pagebreak()
  cover()
  pagebreak()
  set page(margin:(left:40mm,right:30mm,top:40mm,bottom:30mm),numbering:if ar{abjad}else{"i"},number-align:center+bottom)
  set heading(numbering:none)
  show heading:set text(size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(sticky:true,above:lead+6pt,below:lead+6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead+10pt)
  let section(title,body,listed:true)={
    pagebreak(weak:true)
    heading(numbering:none,outlined:listed,title)
    body
  }
  let form-field(label,value)={
    (label,[:],dash(value))
  }
  if not meta.is_blind{
    section(local("id",[SURAT PERNYATAAN PENULIS]),{
      set text(lang:"id",dir:ltr,size:12pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
      [Yang bertandatangan di bawah ini:]
      parbreak()
      grid(columns:(44mm,3mm,1fr),align:left+top,row-gutter:5pt,
        ..form-field("Nama",author),
        ..form-field("NIM",p("student_id")),
        ..form-field("Tempat Tanggal Lahir",p("birth")),
        ..form-field("Alamat",p("address")))
      v(18pt)
      if has(s("declaration")){s("declaration")}else{
        [Menyatakan dengan sesungguhnya bahwa #lower(work) yang saya susun sebagai syarat untuk memperoleh Gelar #qualification #p("qualification") dari Pascasarjana UIN Sunan Gunung Djati Bandung seluruhnya merupakan hasil karya sendiri.]
        parbreak()
        [Adapun bagian-bagian tertentu dalam penulisan #lower(work) yang saya kutip dari hasil karya orang lain dituliskannya sumbernya secara jelas sesuai dengan norma, kaidah dan etika penulisan ilmiah.]
        parbreak()
        [Bila di kemudian hari ditemukan seluruh atau sebagian dari #lower(work) ini bukan hasil karya sendiri atau adanya plagiat dalam bagian tertentu, saya bersedia menerima sanksi pencabutan gelar akademik yang saya sandang dan sanksi lain sesuai dengan peraturan perundang-undangan yang berlaku.]
      }
      v(1fr)
      block(width:100%,align(right,block(width:50mm,{
        [Bandung, #dash(p("date"))]
        parbreak()
        [Penulis,]
        v(15pt)
        [Materai 10.000]
        v(32pt)
        dash(author)
      })))
    },listed:false)
  }
  let abstract-for(code)=if code==meta.lang_code{
    let xs=(s("abstract"),s("abstract-"+code)).filter(has).dedup()
    if xs.len()==0{none}else{xs.join(parbreak())}
  }else{s("abstract-"+code)}
  if ("id","ar","en").any(code=>has(abstract-for(code))){
    pagebreak(weak:true)
    for (code,title) in (("id","ABSTRAK"),("ar","الملخص"),("en","ABSTRACT")){
      let body=abstract-for(code)
      if has(body){
        local(code,{
          set text(size:if code=="ar"{16pt}else{12pt})
          set par(first-line-indent:0pt,leading:2pt,spacing:3pt,justify:true)
          linebox(title,size:if code=="ar"{16pt}else{12pt},weight:"bold")
          if not meta.is_blind{strong(author);[. ]}
          strong(dash(title-for(code)))
          parbreak()
          body
        })
        v(6pt)
      }
    }
  }
  let committee-table(names,count)={
    set text(size:12pt,lang:"id",dir:ltr)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    grid(columns:(9mm,1fr,38mm),stroke:.5pt,inset:6pt,align:left+top,
      grid.cell(fill:luma(220),align:center,[No]),
      grid.cell(fill:luma(220),align:center,[Nama]),
      grid.cell(fill:luma(220),align:center,[Tanda Tangan]),
      ..range(count).map(i=>(align(center,[#(i+1).]),dash(names.at(i,default:"")),[])).flatten())
  }
  if not meta.is_blind{
    section(local("id",if phd{[LEMBAR PERSETUJUAN PROMOTOR]}else{[LEMBAR PERSETUJUAN TESIS]}),{
      set text(lang:"id",dir:ltr,size:12pt)
      linebox(meta.title)
      v(32pt)
      linebox(dash(author))
      linebox([NIM #dash(p("student_id"))])
      v(32pt)
      linebox(if phd{[Tim Promotor]}else{[Menyetujui, #linebreak() Tim Pembimbing]})
      committee-table((p("supervisor"),p("supervisor_2"),p("supervisor_3")),if phd{3}else{2})
      if not phd{
        v(35pt)
        linebox([Mengetahui, #linebreak() Ketua Program Studi])
        v(30pt)
        linebox(dash(p("program_head")))
        linebox([NIP. #dash(p("head_id"))])
      }
    },listed:false)
    section(local("id",if phd{[LEMBAR PENGESAHAN DISERTASI]}else{[LEMBAR PENGESAHAN TESIS]}),{
      set text(lang:"id",dir:ltr,size:12pt)
      linebox(meta.title)
      v(28pt)
      linebox(dash(author))
      linebox([NIM #dash(p("student_id"))])
      v(28pt)
      if phd{linebox([Telah di Uji dan dinyatakan Lulus dalam Ujian Sidang Tertutup pada Tanggal #dash(p("defense_date")) dan Disetujui untuk diajukan pada Sidang Terbuka oleh:])}
      else{linebox([Lulus di Uji pada Tanggal #dash(p("defense_date"))])}
      v(16pt)
      linebox([Tim Penguji])
      if has(s("examiners")){s("examiners")}else{committee-table(p("examiner_names").split(";"),if phd{8}else{3})}
    },listed:false)
    if not phd and has(s("corrections")) {block(width:100%,above:6pt,below:6pt,[Lembar keterangan perbaikan dicetak pada disertasi doktoral. Pilih jenjang doktor.])}
    if phd and has(s("corrections")){section(local("id",[LEMBAR KETERANGAN PERBAIKAN]),s("corrections"),listed:false)}
  }
  section(tr("PEDOMAN TRANSLITERASI","TRANSLITERATION GUIDE","دليل النقحرة"),{
    if has(s("transliteration")){s("transliteration")}else{
      set text(lang:"id",dir:ltr,size:11pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      linebox([PEDOMAN TRANSLITERASI ARAB LATIN],weight:"bold")
      linebox([SKB Menteri Agama dan Menteri Pendidikan dan Kebudayaan RI No. 158/1987 dan No. 0543b/U/1987],size:11pt)
      v(5pt)
      let chars=("ا","ب","ت","ث","ج","ح","خ","د","ذ","ر","ز","س","ش","ص","ض","ط","ظ","ع","غ","ف","ق","ك","ل","م","ن","و","ه","ء","ي")
      let rom=("–","b","t","ṡ","j","ḥ","kh","d","ż","r","z","s","sy","ṣ","ḍ","ṭ","ẓ","‘","g","f","q","k","l","m","n","w","h","’","y")
      let names=("Alif","Ba","Ta","Ṡa","Jim","Ḥa","Kha","Dal","Żal","Ra","Zai","Sin","Syin","Ṣad","Ḍad","Ṭa","Ẓa","‘Ain","Gain","Fa","Qaf","Kaf","Lam","Mim","Nun","Wau","Ha","Hamzah","Ya")
      let rows=range(chars.len()).map(i=>(local("ar",chars.at(i)),names.at(i),rom.at(i))).flatten()
      {
        show table:set text(size:11pt,top-edge:"ascender")
        set table(stroke:.5pt,align:left+top,inset:(top:2pt,bottom:6.5pt,left:3pt,right:3pt))
        table(columns:(23mm,1fr,35mm),table.header([Huruf Arab],[Nama],[Huruf Latin]),..rows)
      }
      v(8pt)
      strong([Vokal dan diftong])
      parbreak()
      [a, i, u; ā, ī, ū; ai, au. Syaddah: konsonan rangkap. Ta’ marbutah: t atau h sesuai konteks. Hamzah: apostrof di tengah/akhir kata.]
    }
  },listed:false)
  if has(s("acknowledgements")){section(tr("KATA PENGANTAR","ACKNOWLEDGEMENTS","الشكر والتقدير"),s("acknowledgements"))}
  let hn(..ns)={
    let n=ns.pos()
    if n.len()==1{[#chapter(n.first())#linebreak()]}
    else if n.len()==2{if ar{[#abjad(n.last()).]}else{numbering("A.",n.last())}}
    else if n.len()==3{numbering("1.",n.last())}else if n.len()==4{if ar{numbering("(1)",n.last())}else{numbering("a.",n.last())}}else{numbering("(a)",n.last())}
  }
  set heading(numbering:hn)
  show heading.where(level:1,numbering:hn):h=>if ar{h}else{upper(h)}
  show heading.where(level:2):set text(style:if ar{"italic"}else{"normal"})
  show heading.where(level:3):set text(style:if ar{"italic"}else{"normal"})
  pagebreak(weak:true)
  heading(numbering:none,outlined:false,tr("DAFTAR ISI","TABLE OF CONTENTS","فهرس المحتويات"))
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry.where(level:1):e=>{
      let h=e.element
      let prefix=if h.numbering==hn{chapter(counter(heading).at(h.location()).first())}else{[]}
      link(h.location(),e.indented(prefix,[#if not ar{upper(e.body())}else{e.body()} #box(width:1fr,e.fill) #e.page()]))
    }
    outline(title:none,depth:3,indent:12pt)
  }
  let listing(title,target)=context if query(target).len()>0{
    section(title,{set par(first-line-indent:0pt,leading:2pt,spacing:lead,justify:false);outline(title:none,target:target)})
  }
  let tabsel=selector(figure.where(kind:table,outlined:true)).after(<uin-body-start>)
  let figsel=selector(figure.where(kind:image,outlined:true)).after(<uin-body-start>)
  listing(tr("DAFTAR TABEL","LIST OF TABLES","قائمة الجداول"),tabsel)
  listing(tr("DAFTAR GAMBAR","LIST OF FIGURES","قائمة الأشكال"),figsel)
  if has(s("appendix")){
    section(tr("DAFTAR LAMPIRAN","LIST OF APPENDICES","قائمة الملاحق"),{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      outline(title:none,target:selector(heading.where(level:1)).after(<uin-appendix-start>),depth:1)
    })
  }
  pagebreak(weak:true)
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom)
  [#metadata(none)<uin-body-start>]
  let fn(n)=[#counter(heading).get().first().#n]
  show figure.where(kind:image):set figure(numbering:fn,supplement:tr([Gambar],[Figure],[شكل]))
  show figure.where(kind:table):set figure(numbering:fn,supplement:tr([Tabel],[Table],[جدول]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:sz,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure:set block(above:lead,below:lead)
  set table(align:if ar{right+top}else{left+top})
  show table:set text(size:if ar{14pt}else{11pt})
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show quote.where(block:true):set par(first-line-indent:15mm,leading:2pt,spacing:2pt,justify:true)
  show footnote.entry:set text(size:if ar{13pt}else{10pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set footnote.entry(separator:line(length:32mm,stroke:.5pt),clearance:12pt,gap:2pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:none)
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading{
      if e.numbering==none{link(it.target,e.body)}
      else if e.level==1 and e.numbering==hn{link(it.target,chapter(counter(heading).at(e.location()).first()))}
      else{it}
    }else{it}
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(footnote).update(0)
  }
  counter(heading).update(0)
  {
    show heading.where(level:1,numbering:hn):h=>{
      pagebreak(weak:true)
      reset()
      h
    }
    s("body")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    section(tr("DAFTAR PUSTAKA","BIBLIOGRAPHY","المراجع"),{
      set par(first-line-indent:0pt,leading:2pt,spacing:lead,justify:false)
      if has(s("bib_manual")){s("bib_manual")}
      let entries=slots.at("bib_entries",default:())
      if entries.len()>0{
        oni-bib-default(mode:"hanging",entries:entries,leading:2pt,entry-spacing:lead,hanging-indent:15mm)
      }else if not has(s("bib_manual")){render-bib(s("bibliography"),size:sz,leading:2pt,hanging-indent:15mm)}
    })
  }
  [#metadata(none)<uin-appendix-start>]
  if has(s("appendix")){
    section(tr("LAMPIRAN","APPENDICES","الملاحق"),{
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: tr([Lampiran],[Appendix],[ملحق]))
      let an(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:an)
      show figure.where(kind:table):set figure(numbering:an)
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      show heading.where(level:1,numbering:"A.1"):h=>{reset();h}
      s("appendix")
    })
  }
  if not meta.is_blind and has(s("vita")){section(tr("RIWAYAT HIDUP","CURRICULUM VITAE","السيرة الذاتية"),s("vita"))}
}
