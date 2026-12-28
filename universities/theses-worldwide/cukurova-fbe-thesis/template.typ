#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}
  let approval-type=if phd{"DOKTORA TEZ ONAYI"}else{"YÜKSEK LİSANS TEZ ONAYI"}
  let degree-en=if phd{"PhD THESIS"}else{"MSc THESIS"}
  let print=g("version",d:"electronic")=="paper"
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let titlecase(c)=if c.has("text"){c.text.split(" ").map(w=>if w==""{w}else if lower(w) in ("ve","veya","ile","ya","da","de","için","gibi"){lower(w)}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")}else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let next()=pagebreak(weak:true)
  let appendix-mode=state("cukurova-appendix",false)
  let lead=8pt
  let cl(c,size:11pt,bold:false,italic:false)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:1.65pt,spacing:1.65pt)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},style:if italic{"italic"}else{"normal"},c))
  })
  set text(font:latin-serif,size:11pt,lang:"tr",region:"TR",fill:black,top-edge:1em,bottom-edge:0pt)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(left:35mm,right:20mm,top:25mm,bottom:25mm),numbering:none)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:12.5mm,all:true))
  let ruled-title(c)=block(width:100%,above:0pt,below:0pt,{
    line(length:100%,stroke:.5pt)
    v(11pt)
    cl(c,size:16pt,bold:true)
    v(11pt)
    line(length:100%,stroke:.5pt)
  })
  {
    v(27pt)
    cl([ÇUKUROVA ÜNİVERSİTESİ],size:18pt)
    v(9pt)
    cl([FEN BİLİMLERİ ENSTİTÜSÜ],size:14pt)
    v(34pt)
    cl(up(degree),size:14pt)
    v(78pt)
    ruled-title(meta.title)
    v(125pt)
    cl(names,size:14pt,bold:true)
    v(1fr)
    cl(g("department"),size:14pt,italic:true)
    v(8pt)
    cl([#g("month"), #g("year")],size:12pt)
    v(44pt)
  }
  next()
  if named{
    if has("approval"){s("approval")}else{
      cl([ÇUKUROVA ÜNİVERSİTESİ],size:12pt,bold:true)
      v(8pt)
      cl([FEN BİLİMLERİ ENSTİTÜSÜ],size:12pt,bold:true)
      v(24pt)
      cl(approval-type,size:14pt,bold:true)
      v(50pt)
      ruled-title(meta.title)
      v(24pt)
      cl(names,size:12pt,bold:true)
      v(24pt)
      cl(g("department"),size:12pt,bold:true,italic:true)
      v(24pt)
      [Bu #degree #g("defense_date") Tarihinde Aşağıdaki Jüri Üyeleri Tarafından Değerlendirilmiş ve #g("approval_vote") ile Kabul Edilmiştir.]
      v(13pt)
      let members=g("committee").split("\n").filter(x=>x!="")
      {
        set par(first-line-indent:0pt,justify:false,leading:1.65pt,spacing:1.65pt)
        let rows=range(if phd{5}else{3}).map(i=>(if i==0{[Jüri]}else{[]},[:],members.at(i,default:"").split("|").first(),if i==0{[(Danışman)]}else{[]},if print{line(length:28mm,stroke:.5pt)}else{[]})).flatten()
        grid(columns:(10mm,4mm,1fr,28mm,30mm),column-gutter:2pt,row-gutter:11pt,align:left+top,..rows)
      }
      v(if phd{35pt}else{65pt})
      {
        set par(first-line-indent:0pt)
        strong([Bu Tez Fen Bilimleri Enstitüsü, #g("department") Hazırlanmıştır.])
        parbreak()
        strong([Tez No: #g("thesis_number")])
      }
      v(17pt)
      align(right,block(width:60mm,{
        set par(first-line-indent:0pt)
        align(center,strong([#g("director") #linebreak() Enstitü Müdürü]))
      }))
      if has("funding"){v(16pt);set text(size:10pt);s("funding")}
      v(14pt)
      set text(size:10pt)
      [#strong[Not:] Bu tezde kullanılan özgün ve başka kaynaktan yapılan bildirişlerin, çizelge ve fotoğrafların kaynak gösterilmeden kullanımı, 5846 sayılı Fikir ve Sanat Eserleri Kanunundaki hükümlere tabidir.]
    }
    if has("approval") and has("funding"){v(16pt);set text(size:10pt);s("funding")}
    next()
  }
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:h=>block(width:100%,above:0pt,below:lead*2+11pt,sticky:true,{set par(first-line-indent:0pt);align(left,strong(h.body))})
  heading(level:1,outlined:false)[İÇİNDEKİLER]
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*5mm),{
      [#e.prefix() #if e.element.numbering=="1.1."{if e.level==1{upc(e.body())}else{titlecase(e.body())}}else{e.body()} #box(width:1fr,repeat[.]) #e.page()]
    }))
    outline(title:none,depth:3)
  }
  next()
  counter(page).update(1)
  set page(numbering:"I",footer:context align(center,counter(page).display("I")),footer-descent:5.4mm)
  let front(t,center:false)={
    next()
    if center{
      show heading:h=>block(width:100%,above:0pt,below:lead*2+11pt,sticky:true,cl(h.body,bold:true))
      heading(level:1,t)
    }else{heading(level:1,t)}
  }
  let abs(en:false)={
    next()
    cl(if en{[CUKUROVA UNIVERSITY]}else{[ÇUKUROVA ÜNİVERSİTESİ]},bold:true)
    v(4pt)
    cl(if en{[INSTITUTE OF NATURAL AND APPLIED SCIENCES]}else{[FEN BİLİMLERİ ENSTİTÜSÜ]},bold:true)
    v(28pt)
    cl(if en{degree-en}else{up(degree)},bold:true)
    v(26pt)
    ruled-title(if en{g("title_en",d:meta.title)}else{meta.title})
    v(22pt)
    cl(names,size:12pt,bold:true)
    v(24pt)
    if named{cl(if en{[Advisor: #g("advisor_en",d:g("advisor"))]}else{[Danışman: #g("advisor")]},size:12pt,bold:true,italic:true)}
    v(34pt)
    cl(if en{g("department_en",d:g("department"))}else{g("department")},size:12pt,bold:true,italic:true)
    v(36pt)
    {
      show heading:h=>block(width:100%,above:0pt,below:lead,sticky:true,cl(h.body,bold:true))
      heading(level:1,if en{[ABSTRACT]}else{[ÖZ]})
    }
    set par(leading:1.65pt,spacing:1.65pt,first-line-indent:(amount:12.5mm,all:true))
    s(if en{"abstract-en"}else{"abstract"})
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    if keys!=(){v(1fr);set par(first-line-indent:0pt);[#strong(if en{[Keywords:]}else{[Anahtar Kelimeler:]}) #keys.join(", ")];v(90pt)}
  }
  if has("abstract"){abs()}
  if has("abstract-en"){abs(en:true)}
  if named and has("acknowledgements"){front([TEŞEKKÜR],center:true);s("acknowledgements")}
  let listfig(t,k)=context if query(figure.where(kind:k,outlined:true)).len()>0{
    front(t)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    outline(title:none,target:figure.where(kind:k,outlined:true),indent:auto)
  }
  listfig([ÇİZELGELER DİZİNİ],table)
  listfig([ŞEKİLLER DİZİNİ],image)
  if has("abbreviations") or has("symbols"){
    front([SİMGELER VE KISALTMALAR])
    set par(first-line-indent:0pt)
    if has("abbreviations"){block(s("abbreviations"))}
    if has("symbols"){block(s("symbols"))}
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:0pt)
  show figure.where(kind:table):set figure(supplement:[Çizelge])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,inset:(bottom:if c.kind==table{4pt}else{0pt}),sticky:c.kind==table, {
    set par(first-line-indent:0pt,justify:false,leading:1.65pt,spacing:1.65pt)
    align(if c.kind==table{left}else{center},[#c.supplement #c.counter.display(c.numbering). #c.body])
  })
  show figure:set block(above:lead,below:lead)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  set table(align:left+top)
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:.9){f}else{
      let n=t.columns.len()
      let w=if t.columns.all(x=>x==auto){155mm}else{measure(t,width:155mm).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context {
        let cont=c.y==0 and here().page()>f.location().page()
        let cap=if cont{
          block(width:w,above:0pt,below:0pt,{
            set text(size:11pt)
            set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
            align(left,[Çizelge #if appendix-mode.at(f.location()){numbering("A",counter(heading).at(f.location()).first())}else{counter(heading).at(f.location()).first()}.#f.caption.counter.at(f.location()).first(). (Devam) #f.caption.body])
          })
        }else{[]}
        let gap=if cont{measure(cap,width:w).height+4pt}else{0pt}
        block(width:if t.columns.all(x=>x==auto){w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if c.y==0 and c.x==0{if cont{place(top+left,pdf.artifact(cap))};place(top+left,dy:gap,line(length:w,stroke:.7pt))}
          if cont{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Denklem])
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(inset:(left:12.5mm))
  show footnote.entry:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show quote.where(block:true):set par(leading:1.65pt,spacing:1.65pt)
  {
    set heading(numbering:"1.1.")
    show heading.where(level:4):set heading(numbering:none,outlined:false)
    show heading.where(level:5):set heading(numbering:none,outlined:false)
    show heading:h=>{
      if h.level==1{
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      block(width:100%,above:if h.level==1{0pt}else{lead},below:if h.level==1{lead*2+11pt}else{lead},sticky:true,{
        set par(first-line-indent:0pt,leading:lead)
        align(left,text(weight:if h.level < 4{"bold"}else{"regular"},style:if h.level >= 4{"italic"}else{"normal"},[#if h.level < 4{numbering(h.numbering,..counter(heading).at(h.location()))} #if h.level==1{upc(h.body)}else{titlecase(h.body)}]))
      })
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    front([KAYNAKLAR])
    if has("bibliography"){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:8.5mm)}else{s("bib_manual")}
  }
  if named and has("cv"){front([ÖZGEÇMİŞ]);s("cv")}
  if has("appendix"){
    next()
    v(1fr)
    {
      show heading:h=>cl(h.body,size:28pt,bold:true)
      heading(level:1)[EKLER]
    }
    v(1fr)
    next()
    counter(heading).update(0)
    appendix-mode.update(true)
    set heading(numbering:"Ek A.")
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{next()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:0pt,below:lead,sticky:true,{set par(first-line-indent:0pt);strong([#numbering("Ek A.",n) #h.body])})
    }
    show heading.where(level:2):set heading(numbering:none,outlined:false)
    let a=s("appendix")
    let elements=if a.has("children"){a.children}else{(a,)}
    if not elements.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Ek]}
    a
  }
}
