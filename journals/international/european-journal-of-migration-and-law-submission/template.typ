#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1.25in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  set par(first-line-indent:(amount:.5in,all:false),leading:lead,spacing:lead,justify:false)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()<=3{numbering("1.1",..n)}else{none}})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:70.8pt,below:43.2pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set block(above:lead,below:lead)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set block(above:lead,below:lead)
  show heading.where(level:3):set text(style:"normal",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:13pt)
  show footnote.entry:e=>context{if not query(<omitted-abstract-note>).any(x=>x.value.loc==e.note.location()){e}}
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(left,strong(meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt)
    let primary=people.position(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if primary==none{primary=people.position(a=>has(a.at("email",default:"")))}
    for (i,a) in people.enumerate(){
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let contacts=("department","address","email","phone","fax","orcid","note","present_address").map(k=>a.at(k,default:"")).filter(has).dedup()
      block([#strong(a.name)#if i==primary{[ (corresponding author)]}#if units.len()>0{[, #units.join("; ")]}#if contacts.len()>0{[; #contacts.join("; ")]}])
    }
  }
  let abstract()={
    if present("abstract"){
      block(sticky:true,strong[Abstract])
      if mode=="complete"{s("abstract")}else{
        {
          show footnote:f=>context{
            pdf.artifact([#metadata((loc:f.location(),body:f.body))<omitted-abstract-note>])
          }
          s("abstract")
        }
        counter(footnote).update(0)
      }
      parbreak()
    }
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let refs()=if mode=="complete" and (present("bibliography") or present("bib_manual")){
    heading(numbering:none)[Reference checking list]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }else if present("bib_manual"){heading(numbering:none)[Author-supplied references];s("bib_manual")}
  let appendix()=if present("appendix"){context{
    let save-h=counter(heading).get()
    let save-i=counter(figure.where(kind:image)).get()
    let save-t=counter(figure.where(kind:table)).get()
    let save-e=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c;parbreak()
    counter(heading).update(save-h);counter(figure.where(kind:image)).update(save-i);counter(figure.where(kind:table)).update(save-t);counter(math.equation).update(save-e)
  }}
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");s("supplementary");return}
  title();identity();abstract()
  if mode!="complete"{context for x in query(<omitted-abstract-note>){footnote([Abstract note: #x.value.body])}}
  s("body");s("tables");s("figures");appendix()
  if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions");section("Permissions","permissions")}
  for (k,l) in (("conflicts","Competing interests"),("ethics","Ethics"),("data-availability","Data availability"),("ai-use","AI disclosure")){section(l,if named{k}else{k+"-blind"})}
  if present("notes"){block([Additional note#footnote(s("notes"))])}
  section("Abbreviations","abbreviations")
  refs()
  section("Additional figure captions","figure-legends");section("Additional table notes","table-legends")
  if mode=="complete"{section("Supplementary material","supplement");s("supplementary")}
  else if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])}
}
