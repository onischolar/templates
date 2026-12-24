#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let info(k,d:"") = str(meta.at(k,default:d))
  let section(k) = slots.at(k,default:none)
  let filled(k) = section(k) not in (none,[])
  let revealed = not meta.is_blind
  let student = if revealed {meta.authors.map(a=>a.name).join(", ")} else {""}
  let thesis-kind = if info("degree_type",d:"master")=="doctor" {[DOKTORA TEZİ]} else {[YÜKSEK LİSANS TEZİ]}
  let print = info("submission",d:"electronic")=="print"
  let phd = info("degree_type",d:"master")=="doctor"
  let caps(x) = upper(x.replace("i","İ").replace("ı","I"))
  let as-text(c) = if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  let format-name(n) = {
    let words=if n==none{("",)}else{str(n).split(" ")}
    if words.len()>1{words.slice(0,-1).join(" ")+ " "+caps(words.last())}else{words.first()}
  }
  let lead=8.7pt
  let fresh()=pagebreak(weak:true)
  set document(title:meta.title,author:if revealed{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"tr",region:"TR",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead+20.7pt,first-line-indent:(amount:1cm,all:true))
  set page(paper:"a4",margin:(left:4cm,right:2.5cm,top:3cm,bottom:2.5cm),numbering:none)
  show link:set text(fill:black)
  let ctr(t,sz:14pt,weight:"bold")=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,text(size:sz,weight:weight,t))
  })
  let institute()={
    ctr([T.C. KOCAELİ ÜNİVERSİTESİ])
    ctr([SOSYAL BİLİMLER ENSTİTÜSÜ])
    ctr(caps(info("department"))+ " ANABİLİM DALI")
    ctr(caps(info("discipline"))+ " BİLİM DALI")
  }
  let cover(inner:false)={
    institute()
    v(if inner{5cm}else{5cm})
    ctr(caps(meta.title))
    v(3cm)
    ctr(thesis-kind)
    v(3cm)
    ctr(format-name(student))
    if inner{
      v(2cm)
      ctr(if revealed{format-name(info("advisor"))}else{""})
    }
    v(1fr)
    ctr([KOCAELİ #info("year")])
  }
  cover()
  fresh()
  cover(inner:true)
  fresh()
  institute()
  v(5cm)
  ctr(caps(meta.title))
  v(3cm)
  ctr(thesis-kind)
  v(2cm)
  {
    set text(size:12pt,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    [Tezi Hazırlayan: #format-name(student)]
    linebreak()
    [Tezin Kabul Edildiği Enstitü Yönetim Kurulu Karar ve No: #if revealed{info("decision")}]
    if revealed and print{
      let names=(info("chair"),)+info("committee").split("\n").filter(x=>x!="")
      let count=calc.max(if phd{5}else{3},names.len())
      v(4pt)
      grid(columns:(auto,1fr,42pt),column-gutter:6pt,row-gutter:16pt,align:left+top,
        ..range(count).map(i=>(
          if i==0{[Jüri Başkanı:]}else{[Jüri Üyesi:]},
          format-name(names.at(i,default:"")),
          [(İmza)]
        )).flatten())
    }
  }
  v(1fr)
  ctr([KOCAELİ #info("year")])
  fresh()
  let ftitle(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:lead+20.7pt,sticky:true)
    show heading:set text(size:12pt,weight:"bold")
    align(center,heading(level:1,outlined:outlined,t))
  }
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom)
  if revealed and filled("acknowledgements"){ftitle([ÖNSÖZ]);section("acknowledgements");fresh()}
  ftitle([İÇİNDEKİLER],outlined:true)
  let is-intro(c)=caps(as-text(c)) in ("GİRİŞ","INTRODUCTİON")
  let is-conclusion(c)=caps(as-text(c)) in ("SONUÇ","CONCLUSİON","CONCLUSIONS")
  let order(n)=("BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU").at(n - 1,default:str(n))
  {
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:1.8pt,inset:(left:if e.level<=2{0pt}else{(e.level - 2)*5mm}),{
      let k=e.element
      let main=k.func()==heading and k.numbering!=none and e.level==1
      let n=if main{counter(heading).at(k.location()).first()}else{0}
      if main and not(is-intro(k.body) or is-conclusion(k.body)){
        ctr([#order(n) BÖLÜM],sz:12pt)
      }
      let num=if k.func()==heading and k.numbering!=none {
        if is-intro(k.body) or is-conclusion(k.body) or counter(heading).at(k.location()).first()==0{[]}else{e.prefix()}
      }else{[]}
      let title=if k.func()==heading and (main or e.level==2) and k.numbering!=none{caps(as-text(k.body))}else{e.body()}
      [#num #title #box(width:1fr,repeat[.]) #e.page()]
    }))
    outline(title:none,depth:5)
  }
  fresh()
  ftitle([ÖZET])
  if filled("abstract"){section("abstract")}
  if meta.keywords_list.len()>0{parbreak();[ *Anahtar Kelimeler:* #meta.keywords_list.join(", ") ]}
  if filled("abstract-en") or info("title_en")!=""{
    fresh()
    {set text(lang:"en");ftitle([ABSTRACT]);section("abstract-en")
    if meta.keywords_en_list.len()>0{parbreak();[*KeyWords:* #meta.keywords_en_list.join(", ")]}}
  }
  if filled("abbreviations") or filled("symbols"){
    fresh()
    ftitle([SİMGE VE KISALTMALAR])
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    if filled("abbreviations"){section("abbreviations")}
    if filled("symbols"){section("symbols")}
  }
  context{
    if query(figure.where(kind:image,outlined:true)).len()>0{
      fresh();ftitle([ŞEKİLLER LİSTESİ])
      set par(leading:1.8pt,spacing:1.8pt)
      outline(title:none,target:figure.where(kind:image))
    }
    if query(figure.where(kind:table,outlined:true)).len()>0{
      fresh();ftitle([TABLOLAR LİSTESİ])
      set par(leading:1.8pt,spacing:1.8pt)
      outline(title:none,target:figure.where(kind:table))
    }
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",footer:context{
    let p=here().page()
    if not query(<kou-chapter>).any(x=>x.location().page()==p){align(center,counter(page).display("1"))}
  })
  counter(heading).update(0)
  let chapter-mark()=[#metadata(none)<kou-chapter>]
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(left,[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body])
  })
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
  // Preserve the native table and add source-required continuation title only.
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let first=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or first==none or first.func()!=table.header or not oni-exceeds-page(t,share:.9){f}else{
      let cols=t.columns.len()
      let w=if t.columns.all(x=>x==auto){145mm}else{measure(t,width:145mm).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context {
        let continued=c.y==0 and here().page()>f.location().page()
        let cap=if continued{block(width:w,above:0pt,below:0pt,{
          set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
          align(left,[#strong[Tablo #f.caption.counter.at(f.location()).first() (Devam).] #f.caption.body])
        })}else{[]}
        let gap=if continued{measure(cap,width:w).height+6pt}else{0pt}
        block(width:if t.columns.all(x=>x==auto){w*c.colspan/cols}else{auto},above:0pt,below:0pt,{
          if c.y==0 and c.x==0{
            if continued{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:w,stroke:.7pt))
          }
          if continued{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:"(1)",supplement:[Denklem])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  {
    set heading(numbering:"1.1.")
    show heading:h=>{
      let n=counter(heading).at(h.location())
      if h.level==1{
        fresh()
        chapter-mark()
        if is-intro(h.body){counter(heading).update(0)}
        v(2*20.7pt)
        if is-intro(h.body) or is-conclusion(h.body){ctr(if is-intro(h.body){[GİRİŞ]}else{[SONUÇ]},sz:12pt)}
        else{
          ctr([#order(n.first()) BÖLÜM],sz:12pt)
          block(width:100%,above:20.7pt,below:20.7pt,sticky:true,{
            set par(first-line-indent:0pt,justify:false)
            strong([#n.first(). #caps(as-text(h.body))])
          })
        }
      }else{
        block(width:100%,inset:(left:if h.level<=2{0pt}else{1cm}),above:20.7pt,below:20.7pt,sticky:true,{
          set par(first-line-indent:0pt,justify:false)
          strong([#if n.first()>0{numbering("1.1.",..n)} #if h.level==2{caps(as-text(h.body))}else{h.body}])
        })
      }
    }
    section("body")
  }
  if filled("bibliography") or filled("bib_manual"){
    fresh()
    ftitle([KAYNAKÇA])
    set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    if filled("bibliography"){render-bib(section("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:1cm)}else{section("bib_manual")}
  }
  if filled("appendix"){
    fresh()
    ftitle([EKLER])
    counter(heading).update(0)
    set par(justify:true,leading:1.8pt,spacing:1.8pt,first-line-indent:1cm)
    set heading(numbering:"Ek 1.",outlined:false)
    show heading.where(level:1):h=>{let n=counter(heading).at(h.location()).first();if n>1{fresh()};block(width:100%,above:12pt,below:12pt,sticky:true,[#strong[Ek #n. #h.body]])}
    section("appendix")
  }
  if revealed and (filled("vita") or filled("cv")){
    fresh()
    ftitle([ÖZGEÇMİŞ])
    if filled("vita"){section("vita")}else{section("cv")}
  }
}
