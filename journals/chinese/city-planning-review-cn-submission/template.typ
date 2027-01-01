#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  let byline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=units.enumerate().map(((i,u))=>{
    let n=u.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#if units.len()>1{[(#(i+1)) ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  let part=m("document_part",d:"main")
  let titles(en:false)={
    if en{
      if has(m("title_en")){block(width:100%,above:8pt,below:4pt,align(center,text(font:latin-serif,size:14pt,weight:"bold",m("title_en"))))}
      if people.len()>0{
        row(byline(en:true),font:latin-serif,size:12pt,base:17pt)
        row(unitline(en:true),font:latin-serif,size:11pt,base:17pt)
      }
    }else{
      block(width:100%,sticky:true,align(center,[
        #text(font:zh-strong,size:18pt,weight:"bold",meta.title)
        #if has(m("subtitle")){linebreak();text(font:zh-serif,size:14pt,m("subtitle"))}
      ]))
      if people.len()>0{
        row(byline(),size:12pt,base:17pt)
        row(unitline(),size:11pt,base:17pt)
      }
    }
  }
  let abs(en:false)={
    let content=s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if has(content){row([#strong(if en{[Abstract: ]}else{[摘要：]})#content],font:if en{latin-serif}else{zh-serif},size:11pt,base:17pt,space:2pt)}
    if kw.len()>0{row([#strong(if en{[Keywords: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:11pt,base:17pt,space:2pt)}
    if not en and has(m("classification")){row([#strong[中图分类号：]#m("classification")],size:11pt,base:17pt,space:2pt)}
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  let separate-intro=has(s("introduction"))
  set heading(numbering:(..args)=>{let ns=args.pos();let first=if separate-intro{ns.first()}else{calc.max(0,ns.first()-1)};numbering("1.1",first,..ns.slice(1))})
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:7.5pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.5pt,spacing:0pt)
  set math.equation(numbering:"(1)",supplement:[式])
  let appendices(doc)={
    counter(heading).update(0)
    set heading(supplement:[附录],numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1{[附录 #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    let nodes=doc.fields().at("children",default:(doc,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).fields().at("depth",default:1)==1)
    let part(c,letter)={
      for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
      counter(math.equation).update(0)
      let n(i)=letter+str(i)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n)
      set math.equation(numbering:i=>"("+n(i)+")")
      c
    }
    if cuts.len()==0{heading(numbering:none)[附录 A];counter(heading).update(1);part(doc,"A")}
    else{for (i,start) in cuts.enumerate(){
      let stop=cuts.at(i+1,default:nodes.len())
      nodes.at(start)
      let pre=if i==0{nodes.slice(0,start)}else{()}
      part((pre+nodes.slice(start+1,stop)).join(),numbering("A",i+1))
    }}
  }
  show footnote.entry:none
  let note-counter=counter("article-endnote")
  let body-flow(doc)={
    show footnote:n=>context{
      note-counter.step()
      context{
        let i=note-counter.get().first()
        [#metadata((index:i,body:n.body))<article-endnote-record>#link(label("article-endnote-"+str(i)),super(numbering("①",i)))]
      }
    }
    doc
  }
  let endnotes()=context{
    let notes=query(<article-endnote-record>).map(x=>x.value)
    let manual=s("notes")
    if notes.len()>0 or has(manual){
      heading(numbering:none)[注释]
      set text(size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:4pt)
      for n in notes{
        block(width:100%,[#metadata(none)#label("article-endnote-"+str(n.index)) #numbering("①",n.index) #n.body])
      }
      if has(manual){manual}
    }
  }
  let has-native-line(c)=c.func()==linebreak or c.fields().at("children",default:()).any(has-native-line)
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    let tr=(:)
    for ln in m("translated_refs").split("\n"){
      let parts=ln.split("=")
      if parts.len()>1 and parts.first()!=""{tr.insert(parts.first(),parts.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(s("bib_manual"),size:11pt,leading:6pt,hanging-indent:2em)
      let entries=slots.bib_entries.map(e=>{
        let trans=tr.at(e.key,default:none)
        if has(trans) and e.lang=="zh" and not has-native-line(e.body){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,trans)])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:11pt,leading:6pt,hanging-indent:2em)
    }else{render-bib(s("bibliography"),size:11pt,leading:6pt,hanging-indent:2em)}
  }
  let author-sheet()={
    heading(numbering:none)[作者信息页]
    row(meta.title,size:14pt,bold:true,base:18pt)
    if not meta.is_blind{
      row(byline(),size:12pt,base:17pt)
      row(unitline(),size:12pt,base:17pt)
      for (tag,k) in (([作者简介：],"author_details"),([联系方式：],"contact"),([※ 基金项目：],"funding")){if has(m(k)){row([#tag#m(k)],size:12pt,base:17pt)}}
      if has(s("acknowledgements")){row([致谢：#s("acknowledgements")],size:12pt,base:17pt)}
      for a in people{if has(a.at("email",default:"")){row([#a.name：#a.email],size:12pt,base:17pt)}}
    }
  }
  if part=="author-info"{author-sheet();return}
  if part=="complete" and not meta.is_blind{author-sheet();pagebreak(weak:true)}
  titles()
  abs()
  titles(en:true)
  abs(en:true)
  if has(s("introduction")){heading(numbering:none)[0 引言];body-flow(s("introduction"));counter(heading).update(0)}
  if has(s("body")){body-flow(s("body"))}
  if has(s("figures")){body-flow(s("figures"))}
  if has(s("tables")){body-flow(s("tables"))}
  if has(s("appendix")){body-flow(appendices(s("appendix")))}
  statement([作者贡献：],"author-contributions",size:12pt)
  statement([利益冲突：],"competing-interests",size:12pt)
  statement([伦理声明：],"ethics-statement",size:12pt)
  statement([生成式人工智能使用声明：],"ai-disclosure",size:12pt)
  endnotes()
  refs()
  if has(s("supplement")){heading(numbering:none)[补充材料];s("supplement")}
}
