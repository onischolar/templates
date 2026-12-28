#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none {d} else {str(x)}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).join(", ")} else {""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd {"Doktora Tezi"} else {"Yüksek Lisans Tezi"}
  let degree-en=if phd {"Ph. D. Thesis"} else {"M. Sc. Thesis"}
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)} else if c.has("children"){c.children.map(upc).join()} else {upper(c)}
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:(x:27.5mm,top:30mm,bottom:20mm),numbering:none)
  set text(font:latin-serif,lang:"tr",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:29.4pt,justify:true)
  set list(spacing:0pt)
  set enum(spacing:0pt)
  let cent(c,sz:12pt,weight:"regular",lead:4pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:4pt,justify:false)
    align(center,text(size:sz,weight:weight,c))
  })
  {
    set par(spacing:0pt,leading:6pt)
    v(20mm)
    cent(up(meta.title),sz:13pt,weight:"bold",lead:9.4pt)
    v(1fr)
    if names!=""{cent(names,sz:13pt,weight:"bold",lead:9.4pt)}
    v(1fr)
    cent([#up(degree)#linebreak()#if g("department")!=""{[#up(g("department")) ANA BİLİM DALI]}],sz:13pt,weight:"bold",lead:9.4pt)
    v(1fr)
    cent([GAZİ ÜNİVERSİTESİ\ FEN BİLİMLERİ ENSTİTÜSÜ],sz:13pt,weight:"bold",lead:9.4pt)
    v(1fr)
    cent(up(g("date_month")),sz:13pt,weight:"bold",lead:9.4pt)
    v(10pt)
  }
  next()
  if named {
    if g("paper_approval",d:"false")=="true" and has("approval") {
      s("approval")
      next()
    }
    cent([ETİK BEYAN],weight:"bold")
    v(8.7pt)
    if has("declaration"){s("declaration")}else{
      [Gazi Üniversitesi Fen Bilimleri Enstitüsü Tez Yazım Kurallarına uygun olarak hazırladığım bu tez çalışmasında;]
      list(
        [Tez içinde sunduğum verileri, bilgileri ve dokümanları akademik ve etik kurallar çerçevesinde elde ettiğimi,],
        [Tüm bilgi, belge, değerlendirme ve sonuçları bilimsel etik ve ahlak kurallarına uygun olarak sunduğumu,],
        [Tez çalışmasında yararlandığım eserlerin tümüne uygun atıfta bulunarak kaynak gösterdiğimi,],
        [Kullanılan verilerde herhangi bir değişiklik yapmadığımı,],
        [Bu tezde sunduğum çalışmanın özgün olduğunu,],spacing:0pt)
      [bildirir, aksi bir durumda aleyhime doğabilecek tüm hak kayıplarını kabullendiğimi beyan ederim.]
    }
    v(20pt)
    align(right,stack(dir:ttb,spacing:8.7pt,line(length:80pt,stroke:.4pt),names,g("defense_date")))
    next()
  }
  let head-rom()=context {
    let origin=query(metadata.where(value:"gazi-front")).first().location().page()
    let n=here().page() - origin + 4
    let pg=here().page()
    let start=query(metadata.where(value:"gazi-body")).first().location().page()
    let blank=query(metadata.where(value:"gazi-front-gap")).any(m=>m.location().page()==pg and start==pg + 1)
    if not blank {align(right,text(size:10pt,numbering("i",n)))}
  }
  set page(numbering:"i",header:head-rom(),footer:none,header-ascent:6.7mm)
  counter(page).update(4)
  metadata("gazi-front")
  set heading(numbering:"1.1.",supplement:[Bölüm])
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:18pt,below:8.7pt,sticky:true)
  let special(t,listed:true)={
    show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
    heading(numbering:none,outlined:listed,level:1,t)
  }
  let front(t,c,listed:true)={
    align(center,special(t,listed:listed))
    c
    next()
  }
  let abstract(en:false)={
    set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
    cent(if en {upper(g("title_en",d:meta.title))} else {up(meta.title)})
    cent([(#if en {degree-en} else {degree})])
    v(10pt)
    if names!="" {cent(names)}
    v(10pt)
    cent(if en {[GAZI UNIVERSITY\ GRADUATE SCHOOL OF NATURAL AND APPLIED SCIENCES]} else {[GAZİ ÜNİVERSİTESİ\ FEN BİLİMLERİ ENSTİTÜSÜ]})
    cent(if en {g("date_en",d:g("date_month"))} else {g("date_month")})
    v(14pt)
    align(center,special(if en {[ABSTRACT]} else {[ÖZET]}))
    if en {s("abstract-en")} else {s("abstract")}
    v(1fr)
    let keys=if en {meta.keywords_en_list} else {meta.keywords_list}
    let labels=if en {("Science Code","Key Words","Page Number","Supervisor","Co-Supervisor")} else {("Bilim Kodu","Anahtar Kelimeler","Sayfa Adedi","Danışman","İkinci Danışman")}
    let rows=(
      if g("science_code")!="" {(labels.at(0),[:],g("science_code"))},
      if keys.len()>0 {(labels.at(1),[:],keys.join(", "))},
      (labels.at(2),[:],context str(counter(page).final().first())),
      if named and g("advisor")!="" {(labels.at(3),[:],if en {g("advisor_en",d:g("advisor"))} else {g("advisor")})},
      if named and g("coadvisor")!="" {(labels.at(4),[:],if en {g("coadvisor_en",d:g("coadvisor"))} else {g("coadvisor")})},
    ).filter(x=>x!=none).flatten()
    grid(columns:(94pt,8pt,1fr),align:left+top,row-gutter:3pt,..rows)
    next()
  }
  if has("abstract"){abstract()}
  if has("abstract-en"){abstract(en:true)}
  if named and has("acknowledgements"){front([TEŞEKKÜR],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0 {
    align(center,special([İÇİNDEKİLER]))
    align(right,underline([Sayfa]))
    {
      set par(leading:2pt,spacing:12pt,justify:false)
      show outline.entry.where(level:1): it=>link(it.element.location(),it.indented(it.prefix(),[#upc(it.body()) #box(width:1fr,repeat[.]) #it.page()]))
      outline(title:none,depth:3,indent:auto)
    }
    next()
  }
  let listings(title,target)=context if query(target).len()>0 {
    align(center,special(title))
    align(right,underline([Sayfa]))
    {set par(leading:2pt,spacing:12pt);outline(title:none,target:target)}
    next()
  }
  listings([ÇİZELGELERİN LİSTESİ],figure.where(kind:table))
  listings([ŞEKİLLERİN LİSTESİ],figure.where(kind:image))
  if has("photos"){front([RESİMLERİN LİSTESİ],s("photos"))}
  if has("maps"){front([HARİTALARIN LİSTESİ],s("maps"))}
  if has("symbols"){front([SİMGELER VE KISALTMALAR],s("symbols"))}
  let chapter=state("gazi-fbe-chapter","")
  let fig-num(n)={
    let c=chapter.get()
    if c==""{str(n)}else{[#c.#n]}
  }
  let bod-head()=context {
    counter(footnote).update(0)
    let origin=query(metadata.where(value:"gazi-body")).first().location().page()
    let p=here().page()
    let n=p - origin + 1
    let blank=query(metadata.where(value:"gazi-blank")).any(m=>m.location().page()==p) and not query(heading.where(level:1)).any(h=>h.location().page()==p)
    if not blank {align(if calc.odd(n){right}else{left},text(size:10pt,str(n)))}
  }
  metadata("gazi-front-gap")
  pagebreak(to:"odd",weak:true)
  set page(numbering:"1",header:bod-head(),footer:none,header-ascent:6.7mm)
  counter(page).update(1)
  metadata("gazi-body")
  counter(heading).update(0)
  let start-odd()={
    pagebreak(weak:true)
    metadata("gazi-blank")
    pagebreak(to:"odd",weak:true)
  }
  set figure(numbering:fig-num,gap:14pt)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:image):set align(left)
  show figure.where(kind:table):set figure(supplement:[Çizelge])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure:set block(above:18pt,below:18pt)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  set math.equation(numbering:n=>[(#fig-num(n))],supplement:[Eş.])
  show ref: r=>context {
    if r.element!=none and r.element.func()==math.equation {
      let el=r.element
      let i=counter(math.equation).at(el.location()).first()
      let n=chapter.at(el.location())
      link(el.location(),[Eş. #n.#i])
    } else {r}
  }
  set table(align:left+top,stroke:.5pt)
  show figure.where(kind:table): f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header {f}
    else {
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=155mm
      let w=if equal {available} else {measure(t,width:available).width}
      // Gazi 3.15 requires a caption above each repeated header.
      // The header top line is placed below that caption, not above it.
      set table(stroke:(_,y)=>if y==0 {(bottom:.5pt)} else {.5pt})
      show table.cell: c=>context {
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued {
          let num=[#chapter.at(f.location()).#f.caption.counter.at(f.location()).first()]
          block(width:w,above:0pt,below:0pt,{
            set text(size:12pt)
            set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
            [Çizelge #num. (devam) #f.caption.body]
          })
        } else {[]}
        let gap=if continued {measure(cap,width:w).height+12pt} else {0pt}
        block(width:if equal {w*c.colspan/n} else {auto},above:0pt,below:0pt,{
          if head and c.x==0 {
            if continued {place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:w,stroke:.5pt))
          }
          if continued {v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table.cell:it=>align(left+top,it)
  show table:it=>align(left,it)
  set footnote.entry(gap:4pt,clearance:12pt,separator:line(length:30%,stroke:.5pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  {
    show heading:set block(above:29.4pt,below:29.4pt,sticky:true)
    show heading.where(level:1):h=>{
      start-odd()
      let n=counter(heading).at(h.location()).first()
      chapter.update(str(n))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      text(size:14pt,weight:"bold",[#numbering("1.",n) #upc(h.body)])
    }
    show heading.where(level:4):h=>underline(text(weight:"regular",h.body))
    show heading.where(level:5):h=>emph(text(weight:"regular",h.body))
    show heading.where(level:6):h=>underline(emph(text(weight:"regular",h.body)))
    s("body")
  }
  if has("bibliography"){
    start-odd()
    align(center,special([KAYNAKLAR]))
    render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:1.25cm)
  }
  if has("appendix"){
    next()
    v(1fr)
    align(center,special([EKLER]))
    v(1fr)
    next()
    counter(heading).update(0)
    set heading(numbering:"EK-1.1.",supplement:[Ek])
    let first=state("gazi-first-app",true)
    show heading.where(level:1):h=>context {
      if first.get(){first.update(false)}else{next()}
      chapter.update(str(counter(heading).at(h.location()).first()))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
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
    }else{heading(level:1)[Ek];a}
  }
  if named and g("paper_approval",d:"false")!="true" and has("biography"){block(width:100%,above:6pt,below:6pt,[Öz geçmiş basılı/onaylı nüsha seçildiğinde yer alır. Bu nüsha için ilgili onay seçeneğini etkinleştirin.])}
  if named and g("paper_approval",d:"false")=="true" and has("biography"){
    next()
    align(center,special([ÖZGEÇMİŞ]))
    s("biography")
  }
  if has("index"){
    next()
    align(center,special([DİZİN]))
    s("index")
  }
}
