#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:none)
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,[],[ ],"",())
  let named = not meta.is_blind
  let authors = if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let idx(a)=units(a).map(u=>orgs.position(x=>x.name==u.name)+1)
  let face=zh-serif
  let english=("Times New Roman",)+latin-serif
  let positions=g("author_positions").split(",")
  let presenter=g("presenter_index",d:1)
  let c=authors.filter(a=>a.at("corresponding",default:false))
  let mark(a)=if orgs.len()>1{idx(a).map(str).join(",")}else{""}
  let names=authors.enumerate().map(((j,a))=>{
    let position=if has(positions.at(j,default:"")) {positions.at(j)}else{a.at("position",default:"")}
    let nm=[#a.name#if has(position){[ #position]}]
    let underline-this=if c.len()>0{a in c}else{j+1==presenter}
    [#if underline-this{underline(nm)}else{nm}#if has(mark(a)){super(mark(a))}]
  }).join([, ])
  let emailgroups=()
  for a in authors{
    let email=a.at("email",default:"")
    if has(email){
      let parts=email.split("@")
      let domain=parts.at(1,default:"")
      let local=parts.at(0)
      let affiliation=idx(a).map(str).join(",")
      if emailgroups.len()>0 and has(domain) and emailgroups.last().at("domain")==domain and emailgroups.last().at("affiliation")==affiliation {
        let prev=emailgroups.pop()
        emailgroups.push((affiliation:affiliation,domain:domain,locals:prev.locals+(local,)))
      }else{
        emailgroups.push((affiliation:affiliation,domain:domain,locals:(local,)))
      }
    }
  }
  let emails=emailgroups.map(g=>{
    let u=if g.locals.len()>1{"{"+g.locals.join(", ")+"}"}else{g.locals.first()}
    [#if orgs.len()>1 and has(g.affiliation){super(g.affiliation)}#u#if has(g.domain){"@" + g.domain}]
  }).join([, ])
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,bottom:30mm,left:25mm,right:25mm),columns:2,numbering:none)
  set columns(gutter:10mm)
  set text(font:face,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:20pt,all:true),leading:3pt,spacing:3pt)
  set heading(numbering:"1.1")
  show heading:set text(font:face,size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:3pt,sticky:true)
  show heading.where(level:2):set block(above:7pt,below:0pt,sticky:true)
  show heading.where(level:3):set block(above:6pt,below:0pt,sticky:true)
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:english,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure.caption(separator:[ ])
  show table:set text(size:9pt)
  set table(inset:3pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(center,{
      text(font:face,size:12pt,weight:"bold",meta.title)
      if has(g("title_en")) and g("title_en")!=meta.title{
        block(above:4pt,text(font:english,size:12pt,weight:"bold",g("title_en")))
      }
      if authors.len()>0{v(6pt);text(size:11pt,names)}
      if orgs.len()>0{
        block(text(size:11pt,orgs.enumerate().map(((j,u))=>[#if orgs.len()>1{super(str(j+1))}#u.name]).join([, ])))
      }
      if has(emails){block(text(font:english,size:10pt,emails))}
    })
    v(8pt)
  })
  let a=s("abstract")
  let b=s("abstract-en")
  let ab=if has(a) and has(b) and a!=b{a;parbreak();b}else if has(b){b}else{a}
  if has(ab) {
    block(width:100%,sticky:true,align(center,strong([Abstract])))
    ab
    parbreak()
  }
  if meta.keywords_list.len()>0 {text(size:10pt,[Keywords: #meta.keywords_list.join(", ")]);parbreak()}
  slots.body
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[부록])
    s("appendix")
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[감사의 글];s("acknowledgements")}
  if has(s("ai-disclosure")){heading(numbering:none)[생성형 AI 활용 공개];s("ai-disclosure")}
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[참고문헌]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:10pt,leading:3pt,entry-spacing:3pt)}
  }
}
