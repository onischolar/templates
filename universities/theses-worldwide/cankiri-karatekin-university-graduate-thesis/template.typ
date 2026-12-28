#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let tr=meta.lang_code=="tr"
  let t(a,b)=if tr{a}else{b}
  show: oni-academic-defaults.with(continued:(none,t("(Devamı)","(Continued)"),t("(Devamı)","(Continued)")),repeat-caption:true,table-align:left)
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let p(k)=if meta.is_blind{""}else{g(k)}
  let author=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let deg=meta.at("degree",default:"master")
  let degree(tr)=if tr{
    if deg=="doctor"{[Doktora Tezi]}else if deg=="art"{[Sanatta Yeterlik Tezi]}else{[Yüksek Lisans Tezi]}
  }else{
    if deg=="doctor"{[Ph.D. Dissertation]}else if deg=="art"{[Proficiency in Art Thesis]}else{[Master’s Thesis]}
  }
  let school=t([ÇANKIRI KARATEKİN ÜNİVERSİTESİ],[ÇANKIRI KARATEKİN UNIVERSITY])
  let institute=t([LİSANSÜSTÜ EĞİTİM ENSTİTÜSÜ],[INSTITUTE OF GRADUATE STUDIES])
  let lead=8.7pt
  let single=1.8pt
  let pitch=20.7pt
  let next()=pagebreak(weak:true)
  let up(x)=if tr{upper(x.replace("i","İ").replace("ı","I"))}else{upper(x)}
  let line-if(v)=if has(v){v;parbreak()}
  let label(c,v)=if has(v){[#c #v];parbreak()}
  let jury=(p("advisor"),p("jury1"),p("jury2"),p("jury3"),p("jury4")).filter(has)
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:meta.lang_code,fill:black)
  set par(first-line-indent:0pt,leading:lead,spacing:12pt,justify:true)
  if g("export_part",d:"thesis")=="spine"{
    let w=int(g("spine_width",d:"30"))*1mm
    set page(width:w,height:297mm,margin:4mm,numbering:none)
    align(center+horizon,rotate(-90deg,reflow:true,block(width:285mm,{
      set text(font:("Calibri",)+latin-sans,size:10pt,weight:"bold")
      set par(leading:2pt,spacing:2pt,justify:false)
      grid(columns:(42mm,1fr,42mm,48mm),column-gutter:2mm,align:center+horizon,
        [#p("student_id") #g("year")],meta.title,degree(tr),author)
    })))
    return
  }
  let blue=rgb("#5D8AB4")
  let dark=rgb("#003349")
  let cover-background=pdf.artifact({
    place(top+left,rect(width:30mm,height:297mm,fill:blue,stroke:none))
    place(top+left,dy:20mm,rect(width:210mm,height:17.4mm,fill:dark,stroke:none))
    place(top+left,dx:34mm,dy:23mm,text(font:("Calibri",)+latin-sans,size:13pt,weight:"bold",fill:white,school))
    for row in range(4){
      for col in range(4){
        place(top+left,dx:151mm+col*13mm,dy:239mm+row*13mm,line(start:(0mm,7mm),end:(7mm,0mm),stroke:1pt+blue))
        place(top+left,dx:158mm+col*13mm,dy:239mm+row*13mm,line(start:(0mm,0mm),end:(7mm,7mm),stroke:1pt+blue))
      }
    }
  })
  let cover(outer)={
    set page(paper:"a4",margin:(left:if outer and tr{50mm}else{40mm},right:25mm,top:25mm,bottom:25mm),footer:[],numbering:none,background:cover-background)
    set text(font:if outer{("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif},size:12pt,top-edge:12pt)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(center,{
      v(18mm)
      if outer and not tr and has(p("student_id")){align(right,text(size:10pt,[#p("student_id") #author]));v(4mm)}
      if not outer{line-if(school)}
      line-if(strong(institute))
      if has(g("discipline")){line-if(if tr{[#g("discipline") ANABİLİM DALI]}else{[DEPARTMENT OF #g("discipline")]})}
      if not outer and has(g("programme")){line-if(if tr{[#g("programme") PROGRAMI]}else{[PROGRAMME OF #g("programme")]})}
      v(1fr)
      text(size:21pt,top-edge:21pt,weight:"bold",up(meta.title))
      v(12mm)
      line-if(strong(author))
      if not outer and has(p("advisor")){
        v(8mm)
        line-if(strong(t([DANIŞMAN],[SUPERVISOR])))
        line-if(strong(p("advisor")))
      }
      if not outer and has(p("funding_statement")){v(4mm);emph(p("funding_statement"));parbreak()}
      v(1fr)
      emph(upper(degree(tr)))
      v(12mm)
      if has(g("date")){strong([ÇANKIRI - #g("date")])}
      v(5mm)
    })
  }
  cover(true)
  next()
  cover(false)
  next()
  counter(page).update(3)
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:25mm,bottom:25mm),numbering:"i",footer:context align(center,text(size:12pt,counter(page).display("i"))),footer-descent:50%,background:none)
  let front(c,listed:true)={
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading:set block(width:100%,sticky:true,above:0pt,below:18pt)
    show heading:set align(center)
    heading(numbering:none,level:1,outlined:listed,c)
  }
  if not meta.is_blind {
    {
      set par(first-line-indent:0pt,leading:single,spacing:7pt,justify:true)
      front(t([TEZ KABUL VE ONAY],[THESIS ACCEPTANCE AND APPROVAL]))
      align(center,strong(school))
      align(center,strong(institute))
      if has(s("approval")){s("approval")}else{
        if has(author) and has(p("defense_date")){
          if tr{
            [Enstitümüz #g("discipline") Anabilim Dalı, #g("programme") Programı öğrencisi #author tarafından hazırlanan #meta.title başlıklı bu çalışma, #p("defense_date") tarihinde yapılan Tez Savunma Sınavı sonucunda #if g("vote",d:"unanimous")=="majority"{[oyçokluğuyla]}else{[oybirliğiyle]} başarılı bulunarak jürimiz tarafından #degree(true) olarak kabul edilmiştir.]
          }else{
            [The study titled #meta.title prepared by #author#if has(g("discipline")){[, student of the Department of #g("discipline")]}#if has(g("programme")){[, Programme of #g("programme")]}, on #p("defense_date"), following the Thesis Defense Examination, was found successful by our committee by #if g("vote",d:"unanimous")=="majority"{[majority vote]}else{[unanimous vote]} and has been accepted as a #degree(false).]
          }
        }else{
          [#if has(author){[#author — ]}#meta.title]
        }
      }
      v(5mm)
      strong(t([TEZ JÜRİSİ ÜYELERİ],[THESIS COMMITTEE MEMBERS]))
      parbreak()
      grid(columns:(28mm,1fr,38mm),column-gutter:3mm,row-gutter:3mm,align:left+top,
        ..jury.enumerate().map(((i,j))=>(block(height:13mm,if i==0{t([Danışman],[Supervisor])}else{t([Üye],[Member])}),j,align(center,[#t([İmza:],[Signature:]) #line(length:22mm)]))).flatten())
      v(5mm)
      align(center,strong(t([ONAY],[APPROVAL])))
      if has(p("board_date")) or has(p("board_number")){
        t([Bu tez, Çankırı Karatekin Üniversitesi Lisansüstü Eğitim Enstitüsü Yönetim Kurulunun #p("board_date") tarih ve #p("board_number") sayılı kararıyla oluşturulan jüri tarafından kabul edilmiştir.],[This thesis has been accepted by the committee established by the decision of the Administrative Board of Çankırı Karatekin University Institute of Graduate Studies dated #p("board_date") and numbered #p("board_number").])
        parbreak()
      }
      v(10mm)
      align(center,line(length:45mm))
      align(center,p("director"))
      align(center,t([Enstitü Müdürü],[Director of Institute]))
    }
    next()
    front(t([BİLİMSEL ETİK BİLDİRİMİ],[SCIENTIFIC ETHICS STATEMENT]))
    if has(s("declaration")){s("declaration")}else{
      t([#degree(true) olarak hazırladığım #meta.title başlıklı çalışmanın öneri aşamasından sonuçlanmasına kadar geçen süreçte bilimsel etiğe özenle uyduğumu, tez içerisindeki tüm bilgileri bilimsel ahlak ve kurallar çerçevesinde elde ettiğimi ve sunduğumu, doğrudan veya dolaylı olarak yaptığım her alıntı için kaynak gösterdiğimi ve yararlandığım eserlerin kaynakçada gösterilenlerden oluştuğunu; ayrıca, yazılı izin alınmış olması dışında tezde herhangi birisine ait kişisel veri bulunmadığını, tezin bizzat teslim ettiğim basılı veya elektronik kopyasında bulunan bana ait kişisel verilerin tezde yer alması için izin verdiğimi ve telif hakkı başkasına ait olan yazılı, görsel, işitsel veya başka biçimdeki herhangi bir malzemenin ancak bilimsel etik ilkeleri çerçevesinde ve/veya gerekli izinler alınarak tezde kullanıldığını beyan ederim.],[As a #degree(false) student, I hereby declare that in the process from the proposal stage to completion of my work titled #meta.title, I have adhered carefully to scientific ethics. I have obtained all information within the framework of scientific morality and rules, and I have properly cited all direct or indirect quotations and the works I have benefited from are those listed in the bibliography. Furthermore, except where written permission has been obtained, there is no personal data of any other person in my thesis. I give permission for the personal data of mine contained in the printed or electronic copy I submitted to be included in my thesis, and that any written, visual, auditory, or other material to which copyright belongs to another person has been used only within the framework of scientific ethical principles and/or with the necessary permissions in my thesis.])
    }
    v(18mm)
    align(right,line(length:45mm))
    align(right,author)
    next()
  }
  if has(s("acknowledgements")) and not meta.is_blind{
    front(t([ÖNSÖZ],[PREFACE]))
    s("acknowledgements")
    parbreak()
    align(right,p("defense_date"))
    align(right,author)
    next()
  }
  let primary=s("abstract")
  let same=if tr{s("abstract-tr")}else{s("abstract-en")}
  let main=if has(primary) and has(same){[#primary#parbreak()#same]}else if has(primary){primary}else{same}
  let second=if tr{s("abstract-en")}else{s("abstract-tr")}
  let keys=meta.at("keywords_list",default:()).join(", ")
  let keys2=if has(g("translated_keywords")){g("translated_keywords")}else{meta.at("keywords_en_list",default:()).join(", ")}
  let abstract(c,turkish,title,keys)=if has(c){
    set text(lang:if turkish{"tr"}else{"en"})
    set par(first-line-indent:0pt,leading:single,spacing:6pt,justify:false)
    front(if turkish{[ÖZET]}else{[ABSTRACT]})
    align(center,{
      line-if(strong(title))
      line-if(if has(p("surname_name")){p("surname_name")}else{author})
      let dep=if tr==turkish{g("discipline")}else{g("discipline_translated")}
      [#degree(turkish)#if has(dep){[, #dep]}]
      parbreak()
      label(if turkish{[Tez Danışmanı:]}else{[Supervisor:]},p("advisor"))
      if has(g("year")){context [#g("year"), #counter(page).final().first() #if turkish{[Sayfa]}else{[pp]}];parbreak()}
    })
    v(5mm)
    block({set par(justify:true);c})
    if has(keys){parbreak();[#strong(if turkish{[Anahtar Kelimeler:]}else{[Keywords:]}) #keys]}
    next()
  }
  if tr{abstract(main,true,meta.title,keys);abstract(second,false,g("translated_title"),keys2)}
  else{abstract(main,false,meta.title,keys);abstract(second,true,g("translated_title"),keys2)}
  front(t([İÇİNDEKİLER],[TABLE OF CONTENTS]))
  {
    set par(first-line-indent:0pt,leading:lead,spacing:0pt,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,inset:(left:(e.level - 1)*10mm),grid(columns:(1fr,auto),column-gutter:6pt,align:(left+top,right+top),[#if e.element.supplement==t([Ek],[Appendix]){t([EK ],[APPENDIX ])}#if e.level==1{strong([#e.prefix() #e.body()])}else{[#e.prefix() #e.body()]} #box(width:1fr,repeat[.])],e.page())))
    outline(title:none,depth:4)
  }
  next()
  let listing(c,target)=context if query(target).len()>0{
    front(c)
    set par(first-line-indent:0pt,leading:lead,spacing:0pt,justify:false)
    outline(title:none,target:target)
    next()
  }
  listing(t([TABLO LİSTESİ],[LIST OF TABLES]),figure.where(kind:table))
  listing(t([ŞEKİL / RESİM / GÖRSEL LİSTESİ],[LIST OF FIGURES / IMAGES / VISUALS]),figure.where(kind:image))
  if has(s("symbols")) or has(s("abbreviations")){
    front(t([KISALTMALAR],[ABBREVIATIONS]))
    s("symbols")
    parbreak()
    s("abbreviations")
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,text(size:12pt,counter(page).display("1"))))
  counter(heading).update(0)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(width:100%,sticky:true,above:18pt,below:12pt)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt,weight:"bold")
  show heading.where(level:1):set block(above:0pt,below:18pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,if h.numbering==none{h.body}else{context [#counter(heading).display(h.numbering). #if h.body.func()==text{up(h.body.text)}else{upper(h.body)}]}))
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show heading.where(level:6):set text(style:"italic")
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure.where(kind:image):set figure(supplement:t([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:t([Tablo],[Table]))
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}] #c.body]))
  show figure.caption.where(position:top):set block(below:5pt)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set footnote.entry(separator:line(length:40mm))
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set align(left)
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
  let chapters(b)={
    let out=()
    let h=none
    let pre=()
    let rest=()
    let blank(x)=x in ([],[ ]) or x.func()==parbreak
    for x in b.at("children",default:(b,)){
      if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
        let last=rest.enumerate().filter(q=>not blank(q.last())).last(default:none)
        let marks=if last!=none and last.last().func()==(context []).func(){rest.slice(last.first())}else{()}
        if marks.len()>0{rest=rest.slice(0,last.first())}
        if h!=none or rest.any(x=>not blank(x)){out.push((h,pre,rest))}
        h=x
        pre=marks
        rest=()
      }else{rest.push(x)}
    }
    if h!=none or rest.len()>0{out.push((h,pre,rest))}
    out
  }
  if has(s("body")){
    for (i,(h,pre,body)) in chapters(s("body")).enumerate(){
      if h!=none{if i>0{next()};reset();pre.join();h}
      body.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    front(t([KAYNAKÇA],[BIBLIOGRAPHY]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:12pt,hanging-indent:18mm)}else{s("bib_manual")}
  }
  if has(s("ethics-approval")) and not meta.is_blind{
    next()
    front(t([ETİK KURUL ONAYI],[ETHICS COMMITTEE APPROVAL]))
    s("ethics-approval")
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:t([Ek],[Appendix]))
    show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,if h.numbering==none{h.body}else{context [#t([EK ],[APPENDIX ])#counter(heading).display(h.numbering) #h.body]}))
    set figure(numbering:n=>[E.#counter(heading).get().first().#n])
    set math.equation(numbering:n=>[(E.#counter(heading).get().first().#n)])
    for (i,(h,pre,c)) in chapters(s("appendix")).enumerate(){
      if i>0{next()}
      reset()
      counter(math.equation).update(0)
      pre.join()
      if h==none{heading(level:1,[])}else{h}
      c.join()
    }
  }
  if has(s("biography")) and not meta.is_blind{
    next()
    front(t([ÖZGEÇMİŞ],[CURRICULUM VITAE]))
    s("biography")
  }
}
