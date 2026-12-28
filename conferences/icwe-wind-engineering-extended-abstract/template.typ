#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let serif=("Times New Roman",)+latin-serif
  let year=g("conference_year",d:"2027")
  let overrides=g("author_display_names").split(";")
  let author-name(i,a)=if has(overrides.at(i,default:"")){overrides.at(i)}else{
    let words=a.name.split(" ").filter(has)
    if words.len()<=1{a.name}else{
      let n=words.len()-1
      let particles=("da","de","del","della","dos","das","di","du","la","le","van","von","der","den","zu","bin","ibn","al")
      while n>0 and lower(words.at(n - 1)) in particles{n = n - 1}
      let initial=words.slice(0,n).map(w=>w.first()+".").join(" ")
      if has(initial){initial+" "+words.slice(n).join(" ")}else{a.name}
    }
  }
  let affiliation-keys(a)=if units(a).len()>0{units(a)}else if has(a.at("email",default:"")){(a.at("email",default:""),)}else{()}
  let unique=authors.map(affiliation-keys).flatten().dedup()
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  set text(font:serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:13.8pt)
  set heading(numbering:"1.1.")
  show heading:it=>context{
    block(width:100%,above:if it.level==1{18pt}else if it.level==2{12pt}else{8pt},below:4pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt)
      set text(size:12pt,weight:if it.level<=2{"bold"}else{"regular"},style:if it.level>=3{"italic"}else{"normal"})
      if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(10pt)}
      if it.level==1{upper(it.body)}else{it.body}
    })
  }
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show math.equation.where(block:true):set block(above:10pt,below:10pt)
  show:oni-academic-defaults
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:it=>context{
    block(width:100%,above:6pt,below:6pt,sticky:true,{
      set text(font:serif,size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      let cap=[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering)#it.separator])}#it.body]
      if it.kind==table{align(left,cap)}else{align(center,cap)}
    })
  }
  show table:set text(font:serif,size:10pt)
  set table(align:left+top,inset:(x:4pt,y:2pt))
  show table.cell:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  show footnote.entry:set text(size:10pt)
  if year=="2027"{place(top+center,dy:-36.65pt,image("icwe17-logo.jpg",width:187pt,alt:"ICWE17 Toronto Canada 2027"))}
  else{place(top+center,dy:-34pt,text(size:16pt,weight:"bold",[ICWE #year]))}
  v(40.8pt)
  if has(meta.title){block(width:100%,below:13pt,sticky:true,align(center,text(size:18pt,weight:"bold",meta.title)))}
  if authors.len()>0{
    block(width:100%,below:8pt,{
      set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
      align(center,text(size:14pt,authors.enumerate().map(((i,a))=>[
        #author-name(i,a)#let marks=affiliation-keys(a).map(u=>numbering("a",unique.position(x=>x==u)+1))
        #if marks.len()>0{super(marks.join(","))}
      ]).join(", ")))
      if unique.len()>0{v(10pt)}
      for (i,u) in unique.enumerate(){
        let emails=authors.filter(a=>affiliation-keys(a).contains(u)).map(a=>a.at("email",default:"")).filter(x=>has(x) and x!=u).dedup()
        align(center,text(size:10pt,style:"italic",[#super(numbering("a",i+1))#u#if emails.len()>0{[, #emails.join(", ")]}]))
      }
    })
  }
  if has(s("abstract")){
    block(width:100%,above:12pt,below:7pt,sticky:true,text(size:10pt,weight:"bold",[SUMMARY]))
    block(width:100%,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      s("abstract")
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,above:10pt,below:13pt,text(size:10pt,style:"italic",[*Keywords:* #meta.keywords_list.join(", ")]))
  }
  s("body");s("tables");s("figures")
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  if has(s("conclusion")){heading(level:1)[Conclusions];s("conclusion")}
  if named{
    if has(s("acknowledgements")){block(width:100%,above:12pt,below:6pt,sticky:true,text(size:10pt,weight:"bold",[ACKNOWLEDGMENTS]));text(size:10pt,s("acknowledgements"))}
    sec("funding",[Funding])
  }
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=mat.at("children",default:(mat,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):set heading(numbering:n=>letter)
        set math.equation(numbering:n=>[(#numbering("A-1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A-1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A-1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:4pt,sticky:true,text(size:12pt,weight:"bold",[Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    block(width:100%,above:12pt,below:6pt,sticky:true,align(right,text(size:10pt,weight:"bold",[REFERENCES])))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:14.4pt)}else{s("bib_manual")}
  }
}
