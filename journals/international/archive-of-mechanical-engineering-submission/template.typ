#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:(x:42mm,y:50mm),numbering:"1",footer-descent:4mm)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:5mm,all:true),leading:1.65pt,spacing:1.65pt)
  set heading(numbering:"1.1")
  show heading:set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:11pt,weight:"regular")
  show heading:set block(sticky:true,above:12pt,below:9pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set block(above:18pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.35pt)
  show figure:set block(above:6pt,below:12pt)
  set table(stroke:.5pt,align:center+horizon)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:1.35pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt)
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let corr=meta.at("corresponding_author",default:"")
  let affs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  let name(a)={
    let v=a.name.split(" ")
    if v.len() > 1{v.slice(0,-1).join(" ")+" "+upper(v.last())}else{upper(a.name)}
  }
  if not meta.is_blind and au.len() > 0{
    {
      set par(first-line-indent:0pt,justify:false,spacing:3pt)
      align(center,text(size:12pt,{
        for (i,a) in au.enumerate(){
          name(a)
          if corr==a.name{"*"}
          let aff=a.at("affiliation",default:"")
          if has(aff) and affs.len() > 1{super(str(affs.position(x=>x==aff)+1))}
          if i < au.len()-1{[, ]}
        }
      }))
      for (i,a) in au.enumerate(){
        let em=a.at("email",default:"")
        if has(em) and (corr==a.name or (not has(corr) and i==0)){
          align(center,text(size:9pt,[\* Corresponding author, email: #em]))
        }
      }
      for (i,a) in au.enumerate(){
        let orcid=a.at("orcid",default:"")
        if has(orcid){align(left,text(size:9pt,[#(i+1). #orcid]))}
      }
      for (i,aff) in affs.enumerate(){
        align(left,text(size:9pt,[
          #if affs.len() > 1{super(str(i+1))} #aff
        ]))
      }
    }
    v(36pt)
  }
  align(center,text(size:13pt,weight:"bold",meta.title))
  if meta.keywords_list.len() > 0{
    v(24pt)
    align(left,text(size:9pt,[*Keywords:* #meta.keywords_list.join(", ")]))
  }
  if has(s("abstract")){
    v(24pt)
    block(inset:(x:5mm),text(size:9pt,{
      set par(first-line-indent:0pt,leading:1.35pt,justify:true)
      s("abstract")
    }))
    v(24pt)
  }
  if has(s("introduction")){heading(level:1,[Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading(level:1,[Conclusions]);s("conclusion")}
  s("figures")
  s("tables")
  s("figure-legends")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>[
      #h.supplement #context numbering(h.numbering,..counter(heading).at(h.location())): #h.body
    ]
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if not meta.is_blind{
    field([Acknowledgements],s("acknowledgements"))
    field([Funding],s("funding"))
    field([Author note],s("author-note"))
  }
  field([Conflict of interest],s("competing-interests"))
  field([Data availability],s("data-availability"))
  field([Ethics],s("ethics-statement"))
  if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,[References])
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    let manual=slots.at("bib_manual",default:none)
    if has(manual){manual}
    let languages=(pl:[Polish],ru:[Russian],uk:[Ukrainian],bg:[Bulgarian],de:[German],fr:[French],es:[Spanish],pt:[Portuguese],it:[Italian],ro:[Romanian],hu:[Hungarian],zh:[Chinese],ja:[Japanese],ko:[Korean],hr:[Croatian],el:[Greek],tr:[Turkish],ar:[Arabic])
    let entries=slots.at("bib_entries",default:()).sorted(key:e=>e.index)
    oni-bib-default(mode:"grid",entries:entries.map(e=>{
      let l=languages.at(e.lang,default:none)
      if l==none{e}else{e+(body:[#e.body (in #l)])}
    }),leading:1.35pt,entry-spacing:1.35pt)
  }
}
