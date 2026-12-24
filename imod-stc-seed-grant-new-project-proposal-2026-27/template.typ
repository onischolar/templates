#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:1in,header:none)
  set text(font:latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:6pt,justify:false)
  set table(align:left+top)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:2pt,below:2pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:468pt,it)).height<=180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let raw(k)=slots.at(k,default:[])
  let has(k)=raw(k) not in (none,[],[ ],"") and measure(block(width:468pt,raw(k))).height>.1pt
  let clear(v)=if v in (none,""){""}else{v}
  let p(k)=clear(meta.at(k,default:""))
  let blind=meta.at("is_blind",default:false)
  let people=if blind{()}else{meta.at("authors",default:())}
  let field(a,k)=clear(a.at(k,default:""))
  let units(a)=a.at("affiliation_list",default:()).map(u=>{
    let en=field(u,"name_en")
    if en==""{field(u,"name")}else{en}
  }).filter(v=>v!="").dedup()
  let title=p("title")
  set document(title:title,author:people.map(a=>field(a,"name")).filter(v=>v!=""))
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  let n=meta.at("copi_count",default:0)
  let nc=if n in (none,""){0}else{calc.max(0,int(n))}
  let head(h)=block(width:100%,above:10pt,below:4pt,sticky:true,strong(h))
  let field-block(k,h)={
    head(h)
    if has(k){raw(k);parbreak()}
  }
  let cover=title!="" or people.len()>0 or has("abstract") or has("alignment") or (not blind and has("trainees"))
  let narrative=has("body") or has("impact") or has("approach")
  let budgets=has("scope") or has("budget") or has("budget-justification")
  block(width:100%,above:0pt,below:10pt,sticky:true,text(size:14pt,weight:"bold")[IMOD Seed Proposal])
  if title!=""{block(width:100%,above:0pt,below:8pt,sticky:true,text(size:16pt,weight:"bold",title))}
  if not blind {
    if people.len()>0 {
      head([Investigators and Collaborators])
      for (i,a) in people.enumerate() {
        let name=field(a,"name")
        let role=if i==0{[PI]}else if i<=nc{[Co-PI]}else{[Collaborator]}
        let position=if i==0{p("pi_title")}else{
          let supplied=p("other_positions").split("\n").at(i - 1,default:"")
          if supplied!=""{supplied}else{field(a,"title")}
        }
        let affs=units(a)
        if name!="" {
          block(above:0pt,below:3pt,breakable:false,{
            [#role: #strong(name)]
            if position!=""{[; #position]}
            if affs.len()>0{[; #affs.join("; ")]}
          })
        }
      }
      let a=people.first()
      let email=field(a,"email")
      let phone=p("pi_phone")
      let address=p("pi_address")
      if (email,phone,address).any(x=>x!="") {
        head([PI Contact Information])
        block(above:0pt,below:4pt,(email,phone,address).filter(v=>v!="").join(linebreak()))
      }
    }
    if has("trainees"){field-block("trainees",[Trainees Receiving Salary Support])}
  }
  field-block("alignment",[IMOD Research Thrusts and Integrative Activities])
  field-block("abstract",[Abstract])
  if narrative or (not cover and not budgets and not refs) {
    if cover{pagebreak(weak:true)}
    head([Project Narrative])
    if has("body"){raw("body");parbreak()}
    if has("impact"){field-block("impact",[Research or Integrative Activities Impact])}
    if has("approach"){field-block("approach",[Approach to Project Goals])}
  }
  if refs {
    pagebreak(weak:true)
    head([References Cited])
    render-bib(raw("bibliography"),size:11pt,leading:2pt,entry-spacing:6pt)
  }
  if budgets {
    pagebreak(weak:true)
    head([Budget Information])
    if has("scope"){field-block("scope",[Statement of Work])}
    if has("budget"){field-block("budget",[Complete Budget, Including Overhead])}
    if has("budget-justification"){field-block("budget-justification",[Budget Justification])}
  }
}
