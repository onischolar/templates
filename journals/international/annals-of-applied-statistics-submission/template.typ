#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let short(v,n)={
    if str(v).clusters().len() <= n{v}else{
      let words=()
      for word in str(v).split(" "){
        if (words+(word,)).join(" ").clusters().len() < n{words.push(word)}else{break}
      }
      if words.len()>0{words.join(" ")+"…"}else{str(v).clusters().slice(0,n - 1).join("")+"…"}
    }
  }
  let rt=short(if has(m("short_title")){m("short_title")}else{meta.title},75)
  let ra=if named and authors.len()>0{short(if has(m("short_authors")){m("short_authors")}else{authors.first().name+if authors.len()>1{" et al."}else{""}},55)}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:612pt,height:792pt,margin:(x:103.5pt,top:65pt,bottom:81pt),
    header-ascent:18%,
    header:context pdf.artifact({
      let p=counter(page).get().first()
      set text(size:6pt)
      if p==1{[Submitted to The Annals of Applied Statistics]}
      else if calc.rem(p,2)==0{grid(columns:(1fr,3fr,1fr),str(p),align(center,ra),[])}
      else{grid(columns:(1fr,3fr,1fr),[],align(center,rt),align(right,str(p)))}
    }),
    footer:context if counter(page).get().first()==1{pdf.artifact(align(center,text(size:10pt,counter(page).display())))})
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:12pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt)
  show heading:h=>context{
    if h.numbering==none{
      let label=h.body.at("text",default:"")
      if label in ("References","Supplementary Material"){block(width:100%,above:8pt,below:3pt,sticky:true,align(center,strong(upper(h.body))))}
      else{strong([#h.body. ])}
    }
    else if h.depth <= 3{
      let label=numbering(h.numbering,..counter(heading).at(h.location()))
      let caption=[#label #h.body. ]
      if h.depth==1{strong(caption)}else{emph(caption)}
    }else{block(width:100%,above:7pt,below:3pt,sticky:true,emph(h.body))}
  }
  set math.equation(numbering:"(1)",number-align:left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure:set block(above:6pt,below:6pt)
  set figure(gap:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let field(t,v)=if has(v){heading(numbering:none,t);v;parbreak()}
  let units(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let primary(a)=units(a).slice(0,calc.min(1,units(a).len()))
  let orgs=authors.map(primary).flatten().dedup()
  let title()={
    set par(first-line-indent:0pt,justify:false)
    if mode!="supplement"{v(16pt)}
    if has(meta.title){block(width:100%,below:10pt,sticky:true,align(center,text(size:11pt,weight:"bold",upper(meta.title))))}
    if named and authors.len()>0{
      let byline=authors.map(a=>{
        let aff=primary(a).map(u=>str(orgs.position(x=>x==u)+1))
        let marks=aff.join(",")
        [#a.name#if has(marks){super(marks)}]
      }).join([, ],last:[ and ])
      block(width:100%,align(center,text(size:11pt,smallcaps([By #byline]))))
      for (i,u) in orgs.enumerate(){
        let emails=authors.filter(a=>u in primary(a)).map(a=>a.at("email",default:"")).filter(has).dedup()
        align(center,block(width:100%,text(size:8pt,[#super(str(i+1)) #u#if emails.len()>0{[, e-mail: #emails.join("; ")]}])))
      }
      for a in authors{
        if has(a.at("email",default:"")) and primary(a).len()==0{block(text(size:8pt,[#a.name: #a.email]))}
        if has(a.at("present_address",default:"")) and a.present_address not in units(a){block(text(size:8pt,[#a.name, present address: #a.present_address]))}
        if has(a.at("note",default:"")){block(text(size:8pt,[#a.name: #a.note]))}
      }
    }
    v(10pt)
  }
  let abstract()={
    if has(s("abstract")){block(width:100%,inset:(x:80pt),{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      
      s("abstract")
    })}
    if meta.keywords_list.len()>0{footnote(numbering:_=>"",[*Keywords and phrases.* #meta.keywords_list.join(", ")])}
    v(10pt)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let items=a.at("children",default:(a,))
    let multi=items.filter(h=>h.func()==heading and h.depth==1).len()>1
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,above:10pt,below:5pt,sticky:true,strong([#if multi{[Appendix #numbering("A",counter(heading).at(h.location()).first()): ]}#h.body]))
    if not items.any(h=>h.func()==heading and h.depth==1){heading[Appendix]}
    a
  }
  let declarations()={
    if named{
      field([Acknowledgments],s("acknowledgements"))
      for a in authors{for u in units(a).slice(calc.min(1,units(a).len())){block([Additional affiliation: #a.name, #u])}}
      field([Funding],s("funding"))
    }
    field([Competing interests],safe("competing-interests"))
    field([Data availability],safe("data-availability"))
    field([Supplementary Material],s("supplementary-material"))
    field([Statement on AI use],safe("ai-declaration"))
  }
  if mode=="supplement"{
    title()
    heading(numbering:none)[Supplementary Material]
    appendix()
    s("supplement")
    refs()
  }else{
    title()
    abstract()
    counter(footnote).update(0)
    oni-run-in-headings(s("body"),levels:(1,2,3))
    s("figures")
    s("tables")
    if mode=="complete"{appendix()}else if has(s("appendix")){[Appendices are supplied as supplementary material.];parbreak()}
    declarations()
    refs()
    if mode=="complete"{field([Supplementary Material],s("supplement"))}
    else if has(s("supplement")){[Supplementary material is submitted separately.]}
  }
}
