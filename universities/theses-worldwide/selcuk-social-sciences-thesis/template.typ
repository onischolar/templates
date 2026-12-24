#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}
  let prg=g("program",d:if phd{"Doktora"}else{"Tezli Yüksek Lisans"})
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let titlecase(c)=if c.has("text"){
    c.text.split(" ").map(w=>if w==""{w}else if lower(w) in ("ve","veya","ile","ya","da","de","için","gibi"){lower(w)}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")
  }else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else{""}
  let unnumbered(c)=up(plain(c)) in ("GİRİŞ","SONUÇ","SONUÇLAR","SONUÇ VE ÖNERİLER","SONUÇ VE TARTIŞMA","INTRODUCTION","INTRODUCTİON","CONCLUSION","CONCLUSİON","CONCLUSIONS","CONCLUSİONS")
  let ord(n)=("BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU").at(n - 1,default:str(n)+".")
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let cl(c,bold:false)=block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt);align(center,text(weight:if bold{"bold"}else{"regular"},c))})
  set text(font:latin-serif,size:12pt,lang:"tr",region:"TR",fill:black,top-edge:1em,bottom-edge:0pt)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:30mm,bottom:30mm),numbering:none)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:12.5mm,all:true))
  let cover()={
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    block(width:100%,align(center,strong(stack(dir:ttb,spacing:10pt,[T.C.],[SELÇUK ÜNİVERSİTESİ],[SOSYAL BİLİMLER ENSTİTÜSÜ],up(g("department")),up(g("discipline"))))))
    place(top+center,dy:183pt,block(width:100%,height:75pt,align(center+horizon,cl(up(meta.title),bold:true))))
    place(top+center,dy:287pt,block(width:100%,height:70pt,align(center+horizon,cl(names,bold:true))))
    place(top+center,dy:392pt,cl(up(degree),bold:true))
    if named{
      place(top+center,dy:470pt,block(width:100%,{
        cl([Danışman],bold:true)
        v(16pt)
        cl(g("advisor"),bold:true)
        if g("coadvisor")!=""{v(12pt);cl([2. Danışman],bold:true);v(8pt);cl(g("coadvisor"),bold:true)}
      }))
      if has("funding"){place(top+left,dy:574pt,block(width:100%,align(center,s("funding"))))}
    }
    place(top+center,dy:626pt,cl([Konya - #g("year")],bold:true))
    v(1pt,weak:false)
  }
  cover()
  next()
  counter(page).update(1)
  set page(numbering:"i",footer:none)
  cover()
  next()
  if named and g("version",d:"defense")=="final"{
    if has("approval"){s("approval")}else{
      [Bu çalışma #g("defense_date") tarihinde aşağıdaki jüri tarafından #g("department"), #g("discipline") Programında #degree olarak kabul edilmiştir.]
      v(108pt)
      cl([Savunma])
      cl([Tez Jürisi])
      let members=g("committee").split("\n").filter(x=>x!="")
      let member(i)={
        let fields=members.at(i,default:"").split("|")
        block(width:100%,above:0pt,below:0pt,{
          set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
          align(center,stack(dir:ttb,spacing:2pt,..fields))
        })
      }
      v(75pt)
      member(0)
      v(80pt)
      grid(columns:(1fr,1fr),column-gutter:10pt,align:center+top,member(1),member(2))
      if phd{v(45pt);grid(columns:(1fr,1fr),column-gutter:10pt,align:center+top,member(3),member(4))}
    }
    next()
  }
  set page(numbering:"i",footer:context align(right,text(size:10pt,counter(page).display("i"))),footer-descent:10mm)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:h=>block(width:100%,above:0pt,below:lead+6pt,sticky:true,cl(h.body,bold:true))
  let front(t,outlined:true)={next();heading(level:1,outlined:outlined,t)}
  if named and has("acknowledgements"){front(g("ack_kind",d:"ÖNSÖZ"));s("acknowledgements")}
  let form(en:false)={
    set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
    cl([T.C.],bold:true)
    v(8pt)
    cl([Selçuk Üniversitesi],bold:true)
    v(8pt)
    cl([Sosyal Bilimler Enstitüsü Müdürlüğü],bold:true)
    v(8pt)
    line(length:100%,stroke:.6pt)
    v(10pt)
    {
      set table(stroke:.5pt,inset:(x:4pt,y:4pt),align:left+top)
      table(columns:(12mm,37mm,1fr),
        table.cell(rowspan:6,align:center+horizon,rotate(-90deg,[Öğrencinin])),
        [Adı – Soyadı],names,
        [Öğrenci No],if named{g("student_id")}else{""},
        [Anabilim Dalı],g("department"),
        [Bilim Dalı],g("discipline"),
        [Programı],prg,
        [Danışmanı],if named{g("advisor")}else{""},
        table.cell(colspan:2)[Tezin Adı],if en{g("title_en",d:meta.title)}else{meta.title})
    }
  }
  let abstract(en:false)={
    next()
    form(en:en)
    v(16pt)
    heading(level:1,if en{[ABSTRACT]}else{[ÖZET]})
    s(if en{"abstract-en"}else{"abstract"})
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    if keys!=(){block([#strong(if en{[Keywords:]}else{[Anahtar Kelimeler:]}) #keys.join(", ")])}
  }
  if has("abstract"){abstract()}
  if has("abstract-en"){abstract(en:true)}
  next()
  front([İÇİNDEKİLER],outlined:false)
  {
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:1.8pt,inset:(left:(e.level - 1)*4mm),{
      if e.level==1 and e.element.numbering=="1.1." and not unnumbered(e.element.body){
        cl([#ord(counter(heading).at(e.element.location()).first()) BÖLÜM],bold:true)
        grid(columns:(1fr,auto),column-gutter:7pt,align:center+top,cl(upc(e.element.body),bold:true),e.page())
      }else{
        let prefix=if e.element.numbering=="1.1." and e.level==1 and unnumbered(e.element.body){[]}else{e.prefix()}
        set text(weight:if e.level==1{"bold"}else{"regular"})
        [#prefix #if e.level==2{titlecase(e.body())}else{e.body()} #box(width:1fr,repeat[.]) #e.page()]
      }
    }))
    outline(title:none,indent:auto,depth:5)
  }
  if has("abbreviations") or has("symbols"){
    front([KISALTMALAR VE SİMGELER])
    set par(first-line-indent:0pt)
    if has("abbreviations"){block(s("abbreviations"))}
    if has("symbols"){block(s("symbols"))}
  }
  let listfig(t,k)=context if query(figure.where(kind:k,outlined:true)).len()>0{
    front(t)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    outline(title:none,target:figure.where(kind:k,outlined:true),indent:auto)
  }
  listfig([TABLOLAR LİSTESİ],table)
  listfig([ŞEKİLLER LİSTESİ],image)
  if has("appendix"){
    front([EKLER LİSTESİ])
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    outline(title:none,target:heading.where(level:1,numbering:"Ek-1."),indent:auto)
  }
  next()
  set page(numbering:"1",footer:context align(right,text(size:10pt,counter(page).display("1"))))
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:g("graphic_type",d:"Şekil"))
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(center,{
    set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
    [#strong[#c.supplement #c.counter.display(c.numbering).] #titlecase(c.body)]
  }))
  show figure:set block(above:12pt,below:12pt)
  show table.cell:set text(size:if g("table_size",d:"12")=="9"{9pt}else if g("table_size",d:"12")=="10"{10pt}else{12pt})
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set table(align:left+top)
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:.9){f}else{
      let n=t.columns.len()
      let w=if t.columns.all(x=>x==auto){145mm}else{measure(t,width:145mm).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context {
        let cont=c.y==0 and here().page()>f.location().page()
        let cap=if cont{
          block(width:w,above:0pt,below:0pt,align(center,{
            set text(size:12pt)
            set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
            [#strong[Tablo #f.caption.counter.at(f.location()).first().] #titlecase(f.caption.body) (Devam)]
          }))
        }else{[]}
        let gap=if cont{measure(cap,width:w).height+6pt}else{0pt}
        block(width:if t.columns.all(x=>x==auto){w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if c.y==0 and c.x==0{if cont{place(top+left,pdf.artifact(cap))};place(top+left,dy:gap,line(length:w,stroke:.9pt))}
          if cont{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:"(1)",supplement:[Denklem])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
  show quote.where(block:true):q=>block(inset:(x:1cm),{
    set text(size:11pt,style:"italic")
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    q.body
  })
  {
    set heading(numbering:"1.1.")
    show heading:h=>{
      if h.level==1{
      next()
      if unnumbered(h.body){
        if up(plain(h.body)) in ("GİRİŞ","INTRODUCTION","INTRODUCTİON"){counter(heading).update(0)}
        block(width:100%,above:0pt,below:lead+6pt,sticky:true,cl(upc(h.body),bold:true))
      }else{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,above:0pt,below:lead+6pt,sticky:true,{
          cl([#ord(n) BÖLÜM],bold:true)
          v(lead)
          cl(upc(h.body),bold:true)
        })
      }
      }else{block(width:100%,above:lead+12pt,below:lead,sticky:true,inset:(left:12.5mm),{set par(first-line-indent:0pt);align(left,strong([#numbering(h.numbering,..counter(heading).at(h.location())) #if h.level==2{upc(h.body)}else{titlecase(h.body)}]))})}
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    front([KAYNAKÇA])
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  if has("appendix"){
    front([EKLER])
    counter(heading).update(0)
    set heading(numbering:"Ek-1.")
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{next()}
      block(width:100%,above:lead,below:lead,sticky:true,{set par(first-line-indent:0pt);strong([#numbering("Ek-1.",n) #h.body])})
    }
    show heading.where(level:2):set heading(numbering:none,outlined:false)
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Ek]}
    a
  }
}
