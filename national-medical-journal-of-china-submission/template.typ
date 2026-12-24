#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let cn=zh-serif+latin-serif
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let r=meta.at("affiliations",default:()).filter(v=>not repr(v).starts-with("\""))
  let keys=r.map(v=>v.name)
  let semi(s)=s.split(regex("[;；\\n]\\s*")).filter(x=>x!="")
  let decompose(s)={
    if s==""{()}else if s in keys{(s,)}else{
      let first=keys.sorted(key:u=>0-u.len()).find(x=>s.starts-with(x+", "))
      if first==none{semi(s)}else{(first,)+decompose(s.slice(first.len()+2))}
    }
  }
  let memberships(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let units=authors.map(memberships).flatten().dedup()
  let field(c,size:10.5pt,font:cn,weight:"regular",indent:0pt,leading:9pt,sticky:false,align-with:left)=block(width:100%,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:indent,leading:leading,spacing:0pt,justify:true)
    set align(align-with);c
  })
  let contacts=authors.filter(a=>a.at("corresponding",default:false)==true)
  let people(en:false)={
    let visible=authors.filter(a=>not en or a.at("name_en",default:"")!="")
    if visible.len()>0{
      v(6pt)
      field(visible.map(a=>{
        let name=if en{emph(a.name_en)}else{a.name}
        let ids=memberships(a).dedup().map(u=>str(units.position(x=>x==u)+1))
        let degree=a.at("degree",default:"")
        [#name#if not en and degree!=""{[（#degree）]}#if ids.len()>0{super(ids.join(","))}]
      }).join(if en{[, ]}else{[，]}),font:if en{latin-serif}else{cn})
      v(4pt)
      for (i,u) in units.enumerate(){
        let match=r.find(x=>x.at("name",default:"")==u and x.at("name_en",default:"")!="")
        let vals=visible.map(a=>{
          let p=memberships(a).position(x=>x==u)
          if p==none{""}else{a.at("affiliation_list",default:()).find(x=>x.name==u).at("name_en",default:"")}
        }).filter(x=>x!="")
        let t=if not en{u}else if match!=none{match.name_en}else{vals.at(0,default:"")}
        if t!=""{
          field(if en{[#super(str(i+1)) #emph(t)]}else{[#str(i+1). #t]},font:if en{latin-serif}else{cn})
        }
      }
      for a in contacts{
        let name=if en{a.at("name_en",default:"")}else{a.name}
        let address=a.at(if en{"address_en"}else{"address"},default:"")
        let mail=a.at("email",default:"")
        let phone=a.at("phone",default:"")
        if name!=""{
          v(4pt)
          let line=[#strong(if en{[Corresponding author:]}else{[通信作者：]}) #name
            #if address!=""{[，#address]}#if phone!=""{[，#if en{[Tel: ]}else{[电话：]}#phone]}
            #if mail!=""{[，Email: #link("mailto:"+mail,mail)]}]
          field(if en{emph(line)}else{line},font:if en{latin-serif}else{cn})
        }
      }
    }
  }
  let abstract(en:false)={
    let k=if en{"abstract-en"}else{"abstract"}
    let heading-text=if en{[【Abstract】]}else{[【摘要】]}
    let label=if en{[【Key words】]}else{[关键词：]}
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    let fund=if meta.is_blind{""}else{get(if en{"funding_en"}else{"funding"})}
    let face=if en{latin-serif}else{cn}
    if k in slots{
      v(8pt);field([#strong(heading-text)#slots.at(k)],font:face,leading:12.5pt)
    }
    if keys.len()>0{v(3pt);field([#strong(label)#keys.join(if en{"; "}else{"；"})],font:face)}
    if fund!=""{v(3pt);field([#strong(if en{[Fund program: ]}else{[基金项目：]})#fund],font:face)}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:21mm,bottom:20mm))
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:2em,leading:12.5pt,spacing:12.5pt,justify:true)
  show regex("[!-~]{50,}"):it=>it.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  field(meta.title,size:16pt,font:cn,weight:"bold",sticky:true)
  people();abstract()
  if get("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0{
    if get("title_en")!=""{
      v(10pt);field(get("title_en"),size:16pt,font:latin-serif,weight:"bold",sticky:true)
    }
    people(en:true);abstract(en:true)
  }
  v(11pt)
  let h-num(..n)={
    let a=n.pos();let k=a.len(); let i=a.last()
    if k==1{[]}else if k==2{str(i)+"."}else if k==3{[（#i）]}else{numbering("①",i)}
  }
  set heading(numbering:h-num)
  show heading:set par(first-line-indent:0pt,leading:7pt)
  show heading:set block(sticky:true,above:9pt,below:5pt)
  show heading:set text(font:zh-sans+latin-serif,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:12pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption: c=>block(width:100%,align(left,c))
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  show figure.caption.where(position:top): c=>block(width:100%,sticky:true,align(left,c))
  show figure.where(kind:image):f=>block(above:8pt,below:8pt,{ show block.where(above:.35em): v=>block(width:100%,align(left,v)); f })
  set table(stroke:none,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let head=t.children.at(0,default:none)
      if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        block(breakable:true,table(columns:t.columns,align:t.align,
          table.header(table.hline(stroke:.7pt),..head.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.7pt)))
      }else{t}
    }
    let parts=f.body.at("children",default:())
    block(breakable:true,above:7pt,below:7pt,if f.caption!=none and parts.len()==2 and parts.first().func()==table{
      f.caption
      {show align:_=>[];show block.where(above:.35em):b=>if b.body.func()!=align{
        field(b.body,font:latin-serif,sticky:true)
      };parts.last()}
      v(3pt);parts.first()
      {show block:b=>if b.body.func()==align{b};parts.last()}
    }else{f})
  }
  slots.body
  if not meta.is_blind and "conflict" in slots{v(5pt);field([#strong[利益冲突]#h(.65em)#slots.conflict])}
  if not meta.is_blind and "author-contributions" in slots{v(5pt);field([#strong[作者贡献声明]#h(.65em)#slots.at("author-contributions")])}
  if not meta.is_blind and "acknowledgements" in slots{v(5pt);field([#strong[致谢]#h(.65em)#slots.acknowledgements])}
  if slots.bibliography!=none{
    v(8pt);field([参考文献],size:12pt,weight:"bold",sticky:true,align-with:center)
    render-bib(slots.bibliography,size:10.5pt,leading:12.5pt)
  }
  if "appendix" in slots{
    v(6pt);set heading(numbering:"A.1");counter(heading).update(0);slots.appendix
  }
}
