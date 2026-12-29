#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let fontset=latin-serif
  let lead=4.6pt
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflicts=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[Declarations of interest: none.]}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:fontset,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:3.56mm,all:false),justify:false)
  set heading(numbering:"1.1.")
  show heading:set block(above:9pt,below:9pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2.78pt,justify:false)
  show heading.where(level:1):set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:1):set block(above:10pt)
  show heading.where(level:2):set text(size:10.5pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:10.5pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:10.5pt,weight:"regular")
  show heading.where(level:5):set text(size:10.5pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:10.5pt,weight:"regular")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2.9pt,spacing:2.9pt,first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show table:set text(size:7.5pt)
  show table.cell:set par(leading:1.1pt,spacing:1.1pt,first-line-indent:0pt,justify:false)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{center+top},inset:(x:4pt,y:3pt))
  show math.equation:set text(size:9pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:e=>context if not query(<jbb-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let start=here()
    counter("jbb-local-note").update(0)
    {
      show footnote:f=>{
        counter("jbb-local-note").step()
        context{
          let mark=numbering("a",counter("jbb-local-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jbb-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<jbb-table-note>).after(start).before(here())){
      block(width:100%,above:3pt,{
        set text(size:7.5pt)
        set par(leading:1.1pt,spacing:1.1pt,first-line-indent:0pt)
        align(left,[#super(m.value.mark) #m.value.body])
      })
    }
  }
  show:oni-figures.with(layout:p=>{
    let cap=if p.number!=none or p.title!=none or p.translated!=none {
      block(width:100%,above:if p.above{0pt}else{5pt},below:if p.above{5pt}else{0pt},sticky:p.above,{
        set text(size:9pt)
        set par(leading:1.35pt,spacing:1.35pt,first-line-indent:0pt,justify:false)
        align(center,[#if p.number!=none{strong(p.number)}#if p.number!=none and p.title!=none{h(5pt)}#p.title])
        if p.translated!=none{parbreak();align(center,p.translated)}
      })
    }
    if p.kind==table{cap;table-body(p.body)}else{p.body;cap}
    if p.note!=none{
      block(width:100%,above:4pt,{
        set text(size:7.5pt)
        set par(leading:1.1pt,spacing:1.1pt,first-line-indent:0pt,justify:false)
        align(if p.kind==table{left}else{center},p.note)
      })
    }
    p.footnotes
  })
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){
    block(width:100%,sticky:true,below:8pt,{
      set text(size:16pt,weight:"bold")
      set par(leading:11.6pt,spacing:11.6pt,justify:false,first-line-indent:0pt)
      align(center,meta.title)
    })
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
  let cofirst=authors.filter(a=>a.at("equal_contribution",default:false))
  let owner=g("present_address_author")
  let identified=has(g("present_address")) and has(owner) and authors.filter(a=>a.name==owner).len()==1
  let contact-note()={
    [Corresponding author#if contacts.len()>1{[s]}. ]
    for (i,a) in contacts.enumerate(){
      if i>0{[; ]}
      [#a.name]
      if has(a.at("email",default:"")){[, #a.email]}
    }
    if has(g("correspondence_address")){[. #g("correspondence_address")]}
    if has(g("telephone")){[. Tel.: #g("telephone")]}
    if has(g("fax")){[. Fax: #g("fax")]}
  }
  let front()={
    title()
    if named{
      set par(leading:3.39pt,spacing:3.39pt,first-line-indent:0pt,justify:false)
      if authors.len()>0{
        authors.map(a=>[
          #a.name
          #if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}
          #if a in contacts{
            if a==contacts.first(){footnote(numbering:n=>"*",contact-note())}else{super("*")}
          }
          #if a in cofirst{
            if a==cofirst.first(){footnote(numbering:n=>"1",[These authors contributed equally to this work and should be considered co-first authors.])}else{super("1")}
          }
          #if identified and a.name==owner{footnote(numbering:n=>"2",[Present address: #g("present_address")])}
        ]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      if contacts.len()==0{
        pair([Correspondence address],g("correspondence_address"))
        pair([Telephone],g("telephone"))
        pair([Fax],g("fax"))
      }
      if not identified and has(g("present_address")){pair([Present address],if has(owner){[#owner: #g("present_address")]}else{g("present_address")})}
      v(8pt)
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let appendix()={
    let content=s("appendix")
    if has(content){
      counter(heading).update(0)
      set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first()).]}else{numbering("A.1",..n.pos())})
      let nodes=content.at("children",default:(content,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1);part=1}
      for e in nodes{
        if e.func()==heading and e.depth==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
  }
  let graphical()=if has(s("graphical-abstract")){
    show figure:f=>f.body
    block(width:130mm,s("graphical-abstract"))
  }
  let supplement()=if has(s("supplementary")){
    field([Supplementary Information],s("supplementary"))
  }
  if mode=="graphical"{
    set page(width:130mm,height:auto,margin:0pt,numbering:none,header:none,footer:none)
    graphical()
  }else if mode=="supplement"{title();supplement();refs()}
  else if mode=="cover"{title();if named{s("cover-letter")}}
  else{
    front()
    {
      set par(first-line-indent:0pt)
      let abbr=has(s("abbreviations"))
      let words=meta.keywords_list
      if has(s("abstract")){
        [*Abstract:* #s("abstract")]
        if abbr and words.len()==0{footnote([Abbreviations: #s("abbreviations")])}
        parbreak()
      }
      if words.len()>0{
        [*Keywords:* #words.join("; ")]
        if abbr{footnote([Abbreviations: #s("abbreviations")])}
        parbreak()
      }
      if abbr and words.len()==0 and not has(s("abstract")){[Abbreviations#footnote(s("abbreviations"))];parbreak()}
    }
    s("body")
    appendix()
    if named{field([Acknowledgements],s("acknowledgements"));field([Funding],s("funding"));field([Role of the funder],s("funder-role"))}
    if has(s("body")) or has(conflicts){heading(numbering:none)[Declaration of Competing Interests];conflicts;parbreak()}
    field([Declaration of Generative AI and AI-assisted Technologies in the Writing Process],priv("ai-declaration"))
    if named{field([Author Contributions],s("author-contributions"))}
    field([Ethical Statement],priv("ethics"))
    refs()
    if mode=="complete"{if has(s("graphical-abstract")){pagebreak(weak:true);field([Graphical Abstract],graphical())};supplement();if named{field([Cover letter],s("cover-letter"))}}
    else{
      if has(s("graphical-abstract")){[The graphical abstract is supplied separately.];parbreak()}
      if has(s("supplementary")){[Supplementary information is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
