#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let present(v)=v!=none and v!=""
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let institutions=affiliations.map(u=>u.name).filter(present).dedup()
  let translation(unit)={
    let r=affiliations.find(u=>u.name==unit and present(u.at("name_en",default:none)))
    if r!=none {r.name_en}
  }
  let contributors(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>present(a.at(k,default:none)))
    if aa.len()>0 {
      align(center,block(sticky:true,below:6pt,aa.map(a=>{
        let nn=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in institutions and (not en or translation(u)!=none))
          .map(u=>str(institutions.position(x=>x==u)+1))
        [#a.at(k)#if institutions.len()>1 and nn.len()>0 {super(nn.join(","))}]
      }).join(if en {", "}else{"，"})))
      let lines=institutions.enumerate().map(((i,u))=>{
        let name=if en {translation(u)}else{u}
        if name!=none {[#if institutions.len()>1 {[#(i+1). ]}#name]}
      }).filter(x=>x!=none)
      if lines.len()>0 {
        align(center,block(below:7pt,if en {[(#lines.join("; "))]}else{[（#lines.join("；")）]}))
      }
    }
  }
  let flow(sz:11pt,pitch:18pt,face:zh-serif,locale:"zh",indent:22pt,just:true)=it=>{
    set text(font:face,size:sz,lang:locale,top-edge:sz,bottom-edge:0pt)
    set par(leading:pitch - sz,spacing:pitch - sz,first-line-indent:(amount:indent,all:true),justify:just)
    it
  }
  let fields=(("基金项目：","funding"),("作者简介：","first_author_bio"),
    ("通信作者：","corresponding_bio"),("联系方式：","contact"))
  let first-page=fields.filter(((_,k))=>present(value(k))).map(((s,k))=>[#strong(s)#value(k)])
  let label-field(k,v,follow:false)=if present(v) {block(sticky:follow,above:5pt,[#strong(k)#v])}
  let section(it)=block(sticky:true,above:10pt,below:7pt,text(font:zh-sans,size:12pt,weight:"bold",it))
  set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(x=>x.name))
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set heading(numbering:"1.1")
  show heading:it=>block(sticky:true,above:if it.level==1 {10pt}else{8pt},below:5pt,
    text(font:zh-sans,size:if it.level==1 {13pt}else{11pt},weight:"bold",it))
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[#h(.5em)])
  show figure.caption:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show:flow()
  {
    show:flow(sz:10.5pt,pitch:16pt,indent:0pt)
    align(center,block(sticky:true,below:9pt,[
      #text(font:zh-sans,size:18pt,weight:"bold",top-edge:18pt,bottom-edge:0pt,meta.title)
      #if named and first-page.len()>0 {set footnote(numbering:_=>[]);footnote(first-page.join(linebreak()))}
    ]))
    if named {contributors()}
    label-field("摘要：",slots.at("abstract",default:none),follow:meta.keywords_list.len()>0)
    if meta.keywords_list.len()>0 {label-field("关键词：",meta.keywords_list.join("；"))}
  }
  if present(value("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:flow(sz:10.5pt,pitch:16pt,face:latin-serif,locale:"en",indent:0pt,just:false)
    if present(value("title_en")) {align(center,block(sticky:true,above:8pt,below:7pt,
      text(size:13pt,weight:"bold",top-edge:13pt,bottom-edge:0pt,value("title_en"))))}
    if named {contributors(en:true)}
    label-field("Abstract: ",slots.at("abstract-en",default:none),follow:meta.keywords_en_list.len()>0)
    if meta.keywords_en_list.len()>0 {label-field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  v(9pt)
  slots.body
  if named and "acknowledgements" in slots {section([致谢]);slots.acknowledgements}
  if "appendix" in slots {{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    section([参考文献])
    show:flow(sz:10.5pt,pitch:16pt,indent:0pt,just:false)
    set par(hanging-indent:20pt)
    {slots.at("bib_manual", default: none)}
    for e in slots.bib_entries {
      block(width:100%,breakable:true,below:5.5pt,{
        if e.target!=none {[#metadata(none)#label(e.target)]}
        if e.label!=none {[#e.label#h(.4em)]}
        e.body
      })
    }
  }
}
