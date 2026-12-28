#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let initials(a,reverse:false)={
    let bits=a.name.split(" ").filter(x=>x!="")
    let family=bits.at(-1,default:"")
    let given=bits.slice(0,calc.max(0,bits.len() - 1)).map(x=>upper(x.clusters().first())+".").join(if reverse{""}else{" "})
    if a.name.contains(","){a.name}else if given==""{family}else if reverse{family+", "+given}else{given+" "+family}
  }
  let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let front-notes=state("conference-front-notes",())
  let float-note(it)=context{
    front-notes.update(notes=>notes+(it.body,))
    super(str(counter(footnote).at(it.location()).first()))
  }
  let after-float()=context{
    let notes=front-notes.get()
    if notes.len()>0{counter(footnote).update(0)}
    for note in notes{
      show footnote:it=>[]
      block(height:0pt,footnote(note))
    }
  }
  show footnote.entry:set par(justify:false,first-line-indent:0pt)

  let year=g("conference_year")
  let n=g("paper_number")
  let yy=if year.len()>=2{year.slice(year.len() - 2)}else{year}
  let code=if n!=""{"0"*calc.max(0,4 - n.len())+n}else{""}
  set page(paper:"us-letter",margin:(top:.5in,bottom:.5in,left:.6in,right:.6in),columns:2,header:none,footer:none)
  set columns(gutter:.3in)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.65pt,spacing:7.65pt)
  set heading(numbering:"1.1")
  show heading:it=>context{
    block(width:100%,above:if it.level==1{18pt}else{6pt},below:if it.level==1{6pt}else{0pt},sticky:true,{
      set text(size:12pt,weight:"regular",style:if it.level>=2{"italic"}else{"normal"})
      set par(justify:false,first-line-indent:0pt)
      let value=if it.level==1{upper(it.body)}else{it.body}
      if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.5em)#value]}else{value}
    })
  }
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show:oni-figures.with(layout:p=>{
    let cap()={
      set text(size:if p.kind==table{10pt}else{9pt})
      if p.kind==table{show figure.caption:set text(size:10pt);show figure.caption:set align(center);p.captions}
      else{p.captions}
    }
    if p.above{cap();p.words;p.body}else{p.body;cap()}
    if p.note!=none{p.note}
    p.footnotes
  })
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true,above:0pt,below:5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set table(align:left+top,inset:3pt,stroke:.5pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let front(float:false)={
    set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:2pt)
    if has(year) or has(n){
      block(width:100%,text(size:14pt,[ARMA #yy#if yy!="" and code!=""{[–]}#code]))
      v(26pt)
    }else{v(42pt)}
    if has(meta.title){block(width:100%,text(size:18pt,meta.title));v(10pt)}
    if named and authors.len()>0{
      for u in authors.map(unit).dedup(){
        let aa=authors.filter(a=>unit(a)==u)
        block(width:100%,text(size:13pt,aa.map(a=>initials(a,reverse:true)).join(", ",last:" and ")))
        for f in u{block(width:100%,text(size:11pt,style:"italic",f))}
      }
    }
    if has(year) or has(g("conference_info")){
      v(18pt)
      {
        set text(font:("Calibri",)+latin-sans,size:9pt)
        set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
        [Copyright #year ARMA, American Rock Mechanics Association]
        if has(g("conference_info")){parbreak();[This paper was prepared for presentation at #g("conference_info").]}
        parbreak()
        [This paper was selected for presentation at the symposium by an ARMA Technical Program Committee based on a technical and critical review of the paper by a minimum of two technical reviewers. The material, as presented, does not necessarily reflect any position of ARMA, its officers, or members. Electronic reproduction, distribution, or storage of any part of this paper for commercial purposes without the written consent of ARMA is prohibited. Permission to reproduce in print is restricted to an abstract of not more than 200 words; illustrations may not be copied. The abstract must contain conspicuous acknowledgment of where and by whom the paper was presented.]
      }
    }
    if has(s("abstract")){
      block(width:100%,above:18pt,{
        set text(size:10pt)
        set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
        if float{show footnote:it=>float-note(it);[*ABSTRACT:* #s("abstract")]}else{[*ABSTRACT:* #s("abstract")]}
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,sticky:true,text(size:10pt,[Keywords: #meta.keywords_list.join("; ")]))}
  }
  context{
    if oni-exceeds-page(front(),columns:1,share:.62){page(columns:1,front())}
    else{place(top,scope:"parent",float:true,clearance:18pt,front(float:true));after-float()}
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  sec("supplementary",[Supplementary material])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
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
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:11.5pt,below:1.5pt,sticky:true,text(size:12pt,weight:"regular",[APPENDIX #letter. #upper(it.body)]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  let entries=slots.at("bib_entries",default:())
  if entries.len()>0 or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bib_manual")){render-bib(s("bib_manual"),size:10pt,leading:1.5pt,entry-spacing:1.5pt)}
    if entries.len()>0{
      let numbered=entries.enumerate().map(((i,e))=>e+(label:[#(i+1).],))
      render-bib(oni-bib-default(mode:"hanging",entries:numbered,hanging-indent:18pt),size:10pt,leading:1.5pt,entry-spacing:1.5pt)
    }
  }
}
