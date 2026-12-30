#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(x:2em))
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:1em,spacing:4pt,leading:4pt)
  set heading(numbering:(..n)=>{let a=n.pos();if a.len()==1{str(a.first()-1)+"."}else{numbering("1.1",a.first()-1,..a.slice(1))}})
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:it=>context{
    let mark=if it.numbering==none{[]}else{[#it.supplement #it.counter.display(it.numbering)]}
    block(width:100%,sticky:it.position==top,[#mark #it.body])
  }
  set table(align:left+top)
  let sec(label,k,required:false)=if required or has(s(k)){
    heading(numbering:none,label)
    if has(s(k)){s(k);parbreak()}
  }
  let identity()=if named and people.len()>0{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let affs=people.map(units).flatten().dedup()
    let first=people.first()
    let note=if has(m("first_author_biography")) or has(first.at("email",default:"")) or people.any(a=>a.at("corresponding",default:false) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or has(a.at("present_address",default:""))) or has(s("funding")){
      footnote[
        #if has(s("funding")){s("funding");parbreak()}
        #if has(m("first_author_biography")) or has(first.at("email",default:"")){[*Biography:* #first.name#if has(m("first_author_biography")){[, #m("first_author_biography")]}#if has(first.at("email",default:"")){[, E-mail: #link("mailto:"+first.email,first.email)]}];parbreak()}
        #for a in people{
          if a.at("corresponding",default:false){[*Corresponding author:* #a.name#if a!=first and has(a.at("email",default:"")){[, E-mail: #link("mailto:"+a.email,a.email)]}];parbreak()}
          if a!=first and not a.at("corresponding",default:false) and has(a.at("email",default:"")){[#a.name, E-mail: #link("mailto:"+a.email,a.email)];parbreak()}
          if has(a.at("orcid",default:"")){[#a.name, ORCID: #a.orcid];parbreak()}
          if has(a.at("present_address",default:"")){[#a.name, present address: #a.present_address];parbreak()}
        }
      ]
    }
    block(width:100%,sticky:true,below:6pt,people.enumerate().map(((i,a))=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if i==0 and note!=none{note}]).join(", "))
    for (i,u) in affs.enumerate(){block(above:2pt,below:2pt,sticky:true,text(style:"italic",size:10pt,[#super(str(i+1)) #u]))}
  }
  if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:15pt,weight:"bold",meta.title))}
  identity()
  if named and people.len()==0{
    if has(m("first_author_biography")){block([*Biography:* #m("first_author_biography")])}
    if has(s("funding")){sec([Funding],"funding")}
  }
  if has(s("abstract")){block(width:100%,above:9pt,below:5pt,[*Abstract:* #s("abstract")])}
  if meta.keywords_list.len()>0{block(width:100%,above:4pt,below:8pt,[*Key words:* #meta.keywords_list.join(", ")])}
  s("body");s("figures");s("tables")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])
    }
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let safe(k)=if named{k}else{k+"-blind"}
  if named{sec([Acknowledgements],"acknowledgements")}
  sec([Conflict of interest],safe("competing-interests"),required:true)
  if not has(s(safe("competing-interests"))) and m("no_conflict",d:false){[The authors declare no competing interests.];parbreak()}
  sec([Data availability],safe("data-availability"))
  if named{sec([Author contributions],"author-contributions")}
  sec([AI disclosure],safe("ai-declaration"))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3.5pt,entry-spacing:3pt,hanging-indent:6mm)}else{s("bib_manual")}
  }
  sec([Supplementary material],"supplement")
}
