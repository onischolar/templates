#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let g(k)=meta.at(k,default:"")
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let running=if has(g("running_title")){upper(g("running_title"))}else{upper(meta.title)}
  set page(paper:"us-letter",margin:(left:41.9mm,right:47.7mm,top:43.7mm,bottom:46.1mm),numbering:"1",
    header:context{
      let n=counter(page).get().first()
      if n>1{
        set text(size:9pt)
        let title=if calc.odd(n){running}else{if named and authors.len()>0{authors.map(a=>a.name).join(", ")}else{running}}
        pdf.artifact({
          let short=if measure(text(title)).width>98mm{title.clusters().slice(0,calc.min(47,title.clusters().len())).join("")+"…"}else{title}
          grid(columns:(14mm,1fr,14mm),align:(left,center,right),
            if calc.even(n){str(n)}else{[]},short,if calc.odd(n){str(n)}else{[]})
          line(length:100%,stroke:.4pt)
        })
      }
    },footer:context{if counter(page).get().first()==1{align(center,counter(page).display("1"))}})

  set text(font:("Latin Modern Roman",)+latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:9mm,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n)}else{numbering("1.1",..n)})
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):it=>align(center,if it.numbering==none{it}else{upper(it)})
  show heading.where(level:2):set text(size:12pt)
  set math.equation(numbering:"(1)",number-align:left)
  let targets(c)={if c.func()==ref{(c.target,)}else{let kids=c.at("children",default:());let b=c.at("body",default:none);let child=c.at("child",default:none);let cap=c.at("caption",default:none);kids.map(targets).flatten()+(if b==none{()}else{if b.func()==text{()}else{targets(b)}})+(if child==none{()}else{targets(child)})+(if cap==none{()}else{targets(cap)})}}
  let used=slots.keys().filter(k=>k!="bib_entries").map(s).filter(has).map(targets).flatten()
  show math.equation.where(block:true):e=>{
    if e.numbering==none{return e}
    let id=e.at("label",default:none)
    if id==none or id not in used{
      counter(math.equation).update(n=>calc.max(0,n - 1))
      math.equation(e.body,block:true,numbering:none,alt:e.alt)
    }else{e}
  }
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,numbering(e.numbering,..counter(math.equation).at(e.location())))}else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption:set align(center)
  set table(inset:(x:2pt,y:2pt),stroke:.5pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:1.6pt,spacing:1.6pt,first-line-indent:0pt)
  show regex("[!-~]{40,}"):x=>x.text.clusters().chunks(8).map(v=>v.join("")).join(sym.zws)
  {
    set par(first-line-indent:0pt,justify:false)
    align(center,text(size:12pt,weight:"bold",upper(meta.title)))
    if named and authors.len()>0{
      align(center,text(size:12pt,style:"italic",authors.map(a=>[
        #a.name#if a.at("corresponding",default:false){super("*")}
      ]).join(", ",last:" and ")))
    }
    if has(g("msc_primary")) or has(g("msc_secondary")){
      footnote(numbering:n=>[],[2020 Mathematics Subject Classification. #((g("msc_primary"),g("msc_secondary")).filter(has).join("; "))])
    }
    if meta.keywords_list.len()>0{
      footnote(numbering:n=>[],[Keywords and Phrases. #meta.keywords_list.join(", ")])
    }
    if named{
      let cor=authors.filter(a=>a.at("corresponding",default:false))
      if cor.len()>0{footnote(numbering:n=>[],[#super("*") Corresponding author: #cor.map(a=>a.name).join(", ")])}
    }
    if has(s("abstract")){
      block(width:108.3mm,align(center,{set text(size:9pt);set par(justify:true,first-line-indent:0pt);s("abstract")}))
    }
  }
  counter(footnote).update(0)
  slots.body
  s("tables");s("figures")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>numbering("(A1)",calc.max(1,counter(heading).get().first()),n))
    show heading.where(level:1):h=>context{
      let n=counter(heading).at(h.location())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(above:6pt,below:6pt,sticky:true,align(center,strong([Appendix #numbering("A",n.first()). #h.body])))
    }
    s("appendix")
  }
  if named{
    head([Acknowledgements],s("acknowledgements"))
    head([Funding],s("funding"))
    head([Author contributions],s("author-contributions"))
  }
  head([Competing interests],if named{s("competing-interests")}else{s("competing-interests-blind")})
  head([Supplementary material],s("supplementary"))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:3pt)}else{s("bib_manual")}
  }
  if named{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
    for a in authors{
      block(above:5pt,[#strong(a.name)
        #for u in units(a){linebreak();u}
        #for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")){if has(v){linebreak();v}}
      ])
    }
    s("author-note")
  }
}
