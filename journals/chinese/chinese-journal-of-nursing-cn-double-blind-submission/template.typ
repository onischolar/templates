#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let plain(c,fs:10.5pt,pitch:18pt,font:cn,weight:"regular",style:"normal",edge:left,hang:0pt)=if c not in ([],none,""){
    block(width:100%,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:hang,leading:pitch - fs,spacing:pitch - fs,justify:edge==left)
      align(edge,c)
    })
  }
  let note(tag,k,en:false,private:false)=if m(k)!="" and (not private or not blind){
    plain([#strong(tag)#m(k)],font:if en{latin-serif}else{cn})
  }
  let registry=meta.at("affiliations",default:())
  let unit-names=registry.map(x=>x.name)
  let split(s)=if s==""{()}else if s in unit-names{(s,)}else{
    let first=unit-names.sorted(key:x=>-x.len()).find(x=>s.starts-with(x+", "))
    if first==none{s.split(regex("[;；] *")).filter(x=>x!="")}else{(first,)+split(s.slice(first.len()+2))}
  }
  let units(a)=split(a.at("affiliation",default:""))
  let us=authors.map(units).flatten().dedup()
  let bylines(en:false)={
    let nn=if en{"name_en"}else{"name"}
    let all=authors.filter(a=>a.at(nn,default:"")!="").map(a=>{
      let ix=units(a).dedup().map(u=>str(us.position(x=>x==u)+1))
      [#a.at(nn)#if ix.len()>0{super(ix.join(","))}]
    })
    if all.len()>0{plain(all.join(if en{", "}else{"，"}),font:if en{latin-serif}else{cn},style:if en{"italic"}else{"normal"})}
    for (i,u) in us.enumerate(){
      let provided=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
      let txt=if not en{u}else if provided!=none{provided.name_en}else{
        authors.map(a=>{
          let ix=units(a).position(x=>x==u)
          if ix==none{""}else{a.at("affiliation_en",default:"").split(regex("[;；] *")).at(ix,default:"")}
        }).find(x=>x!="")
      }
      if txt not in ("",none){plain([#(i+1). #txt],font:if en{latin-serif}else{cn},style:if en{"italic"}else{"normal"})}
    }
    note(if en{[Corresponding author: ]}else{[通信作者：]},if en{"correspondence_en"}else{"correspondence"},en:en,private:true)
  }
  let abstract(en:false)={
    let en-labels=("Objective","Methods","Results","Conclusions")
    let cn-labels=("目的","方法","结果","结论")
    let name=("objective","methods","results","conclusions")
    let a=name.zip(if en{en-labels}else{cn-labels}).map(((k,label))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if c!=[]{[#strong(label)#h(.55em)#c]}
    }).filter(x=>x!=none)
    let data=if a.len()>0{a.join([　])}else{s(if en{"abstract-en"}else{"abstract"})}
    if data!=[]{
      show figure.where(kind: image): _ => if en{[ (Figure omitted from abstract; move to the main text.) ]}else{[（摘要中的图未排入，请移至正文。）]}
      show figure.where(kind: table): _ => if en{[ (Table omitted from abstract; move to the main text.) ]}else{[（摘要中的表未排入，请移至正文。）]}
      show table: _ => if en{[ (Table omitted from abstract; move to the main text.) ]}else{[（摘要中的表未排入，请移至正文。）]}
      show image: _ => if en{[ (Image omitted from abstract; move to the main text.) ]}else{[（摘要中的图片未排入，请移至正文。）]}
      plain([#strong(if en{[【Abstract】]}else{[【摘要】]}) #data],font:if en{latin-serif+zh-serif}else{cn})
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:20mm),header:none,footer:none)
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:21pt,all:true),justify:true)
  let only=not blind and m("authors_only")=="yes"
  let private-sheet={
    plain(meta.title,fs:16pt,pitch:27pt,weight:"bold")
    bylines()
    note([联系电话：],"telephone")
    if m("title_en")!=""{plain(m("title_en"),fs:14pt,pitch:21pt,font:latin-serif,weight:"bold")}
    bylines(en:true)
    note([基金项目：],"funding")
    note([Fund program: ],"funding_en",en:true)
    note([伦理审批：],"ethics")
    note([临床试验注册：],"registration")
    note([利益冲突　],"conflict")
    note([作者贡献声明　],"contributions")
    if s("acknowledgements")!=[]{plain([#strong[志谢　]#s("acknowledgements")])}
  }
  if only{return private-sheet}
  if not blind and (authors.len()>0 or m("correspondence")!="" or m("correspondence_en")!=""){private-sheet;pagebreak()}
  plain(meta.title,fs:16pt,pitch:27pt,weight:"bold")
  abstract()
  if meta.keywords_list.len()>0{plain([#strong[关键词：]#meta.keywords_list.join("；")])}
  if m("title_en")!=""{v(7pt);plain(m("title_en"),fs:14pt,pitch:21pt,font:latin-serif,weight:"bold")}
  abstract(en:true)
  if meta.keywords_en_list.len()>0{plain([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif+zh-serif)}
  if s("abstract")!=[] or s("abstract-en")!=[]{v(9pt)}
  let body=slots.body
  let f=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=f!=none and f.body in ([前言],[绪论],[引言],[Introduction])
  set heading(numbering:(..c)=>{
    let d=c.pos()
    let top=d.first() - if intro{1}else{0}
    if top==0 and d.len()==1{[]}
    else if d.len()<=3{numbering("1.1",top,..d.slice(1))}
    else{numbering("（1）",d.last())}
  })
  show heading:t=>context{
    let num=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    if not (intro and t.depth==1 and t.body==f.body){
      block(sticky:true,above:if t.depth==1{8pt}else{4.5pt},below:3pt,
        plain([#if num!=[]{[#num#h(.7em)]}#t.body],fs:if t.depth==1{12pt}else{10.5pt},
          weight:"bold",edge:left))
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9pt,font:cn)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show regex("[!-~]{48,}"):t=>t.text.clusters().chunks(13).map(c=>c.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let rows(k,n)=m(k).split("\n").map(v=>v.split("｜")).filter(x=>x.len()==2 and x.first()==str(n))
  set figure(gap:5pt)
  show figure.caption:set align(left)
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set table(stroke:none,inset:(x:2.4pt,y:3pt),align:center)
  show table:set text(size:9pt,font:cn)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure:f=>{
    let t=f.kind==table
    if not (f.kind in (image,table)){f}
    else{
      let index()=counter(figure.where(kind:f.kind)).at(f.location()).first()
      if t{context{
        let seq=f.body.at("children",default:())
        let paired=seq.len()==2 and seq.first().func()==table
        show block.where(above:.35em):v=>if not paired or v.body.func()==align{v}

        let selected=rows("table_rules",index()).map(x=>x.last())
        show table:tab=>{
          let head=tab.children.at(0,default:none)
          let cells=tab.children
          if head!=none and head.func()==table.header and not cells.any(v=>v.func()==table.hline){
            let n=head.children.len()
            let mid=()
            for (j,c) in cells.slice(1).enumerate(){
              if calc.rem(j,n)==0{
                let row-no=str(calc.floor(j/n)+1)
                if row-no in selected{mid.push(table.hline(stroke:.45pt))}
              }
              mid.push(c)
            }
            let translated=table.cell(colspan:n,inset:0pt,context if paired and here().page()==f.location().page(){
              show block.where(above:.35em):v=>if v.body.func()!=align{
                context plain([Table #index() #v.body],fs:9pt,pitch:14.4pt,font:latin-serif,edge:center)
              }
              seq.last()
            })
            table(columns:tab.columns,align:tab.align,
              table.header(translated,table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),
              ..mid,table.hline(stroke:.8pt))
          }else{tab}
        }
        f
      }}else{
        show figure.caption.where(position:bottom):c=>{
          show block.where(above:.35em):v=>if v.body.func()==align{v}else{
            context plain([Figure #index() #v.body],fs:9pt,pitch:14.4pt,font:latin-serif,edge:left)
          }
          c
        }
        context{
          let fields=rows("figure_notes",index())
          if fields.len()==0{f}else{
            block(width:100%,sticky:true,f)
            for x in fields{plain(x.last(),fs:9pt,pitch:14.4pt)}
          }
        }
      }
      if t{context{
        for x in rows("table_notes",index()){plain(x.last(),fs:9pt,pitch:14.4pt)}
      }}
    }
  }
  note([伦理审批：],"ethics_blind")
  note([临床试验注册：],"registration_blind")
  body
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if s("appendix")!=[]{ render-appendix(s("appendix")) }
  let disclosure(head,k)=if m(k)!=""{
    plain([#text(head,font:hei,weight:"bold")#h(1em)#m(k)],fs:7.5pt,pitch:12pt)
  }
  disclosure([利益冲突],"conflict_blind")
  disclosure([作者贡献声明],"contributions_blind")
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    block(sticky:true,plain([参考文献],fs:12pt,weight:"bold",edge:center))
    let translations=m("reference_translation").split("\n").map(l=>l.split("｜")).filter(v=>v.len()==2 and v.last()!="")
    set text(size:9pt)
    {set par(first-line-indent:0pt,leading:14.4pt,spacing:14.4pt);(slots.at("bib_manual", default: none))}
    oni-bib-default(entries:slots.bib_entries.map(e=>{
      let t=translations.find(v=>v.first()==e.key)
      if e.lang=="zh" and t!=none{e.insert("body",[#e.body#linebreak()#text(t.last(),font:latin-serif)])}
      e
    }),leading:14.4pt,entry-spacing:14.4pt)
  }
}
