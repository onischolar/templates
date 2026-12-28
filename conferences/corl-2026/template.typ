#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let local(k)=slots.at(k,default:none)
  let footer=context{
    if here().page()==1{
      align(left,text(size:9pt,if blind{
        [Submitted to the 10th Conference on Robot Learning (CoRL 2026). Do not distribute.]
      }else{[10th Conference on Robot Learning (CoRL 2026), Austin, Texas, USA.]}))
      v(8pt)
    }
    align(center,text(size:10pt,counter(page).display("1")))
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:1.5in,y:1in),footer:footer,footer-descent:28pt)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:.72em,bottom-edge:.15em)
  set par(justify:true,leading:2.3pt,spacing:7.8pt,first-line-indent:0pt)
  set list(spacing:2pt,indent:3em)
  set enum(spacing:2pt,indent:3em)
  set heading(numbering:"1.1")
  show heading:set text(font:latin-serif,size:10pt,weight:"bold")
  show heading:set par(justify:false)
  show heading:set block(above:8pt,below:4pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set block(above:9pt,below:7pt)
  show heading.where(level:4):set block(above:5pt,below:2pt)
  set math.equation(numbering:"(1)")
  set footnote.entry(clearance:9pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2.2pt)
  show figure.where(scope:"parent"):set figure(scope:"column",placement:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  show figure.caption:set text(size:10pt)
  let address(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup().join("; ")
  let groups=authors.map(a=>address(a)).dedup()
  v(7pt)
  align(center,{set par(leading:4pt,spacing:4pt);text(size:16pt,weight:"bold",top-edge:.85em,bottom-edge:.15em,meta.title)})
  v(11pt)
  if blind{
    align(center)[#strong[Anonymous Author(s)]\ Affiliation\ Address\ #raw("email")]
  }else if authors.len()>0{
    align(center,grid(columns:calc.min(2,groups.len()),column-gutter:12pt,row-gutter:9pt,
      align:center+top,..groups.map(unit=>{
        let people=authors.filter(a=>address(a)==unit)
        [
          #strong(people.map(a=>a.name).join([, ]))
          #if unit!=""{linebreak();unit}
          #for a in people.filter(a=>a.at("email",default:"")!=""){linebreak();text(font:mono-stack,size:8.5pt,a.email)}
        ]
      })))
  }
  v(13pt)
  set par.line(numbering:"1") if blind
  if local("abstract") not in (none,[]){
    block(inset:(x:2.5em),[*Abstract:* #local("abstract")])
  }
  if meta.keywords_list.len()>0{
    block(inset:(x:2.5em),[*Keywords:* #meta.keywords_list.join(", ")])
  }
  slots.body
  if local("limitations") not in (none,[]){
    heading([Limitations])
    local("limitations")
  }
  if not blind and local("acknowledgements") not in (none,[]){
    {
      show heading.where(level:1):set text(size:10pt)
      show heading.where(level:1):set block(above:8pt,below:4pt)
      heading(numbering:none,level:1,[Acknowledgments])
    }
    local("acknowledgements")
  }
  if local("bibliography") not in (none,[]){
    heading(numbering:none,[References])
    render-bib(slots.bibliography,size:10pt,leading:2.3pt,entry-spacing:5.5pt)
  }
  if local("appendix") not in (none,[]){
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    local("appendix")
  }
}
