#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let a=if b{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let body-size=10.5pt
  let pitch=12.6pt
  let bands=meta.at("affiliations",default:())
  let names=bands.map(x=>x.name)
  let parts(s)={
    if s==""{()}
    else if s in names{(s,)}
    else{
      let p=names.sorted(key:x=>-x.len()).find(x=>s.starts-with(x+", "))
      if p==none{s.split(regex("[;；] *")).filter(x=>x!="")}
      else{(p,)+parts(s.slice(p.len()+2))}
    }
  }
  let affiliation(x)=parts(x.at("affiliation",default:""))
  let places=a.map(affiliation).flatten().dedup()
  let resp=get("corresponding").split(regex("[,，] *")).dedup()
  let row(c,n:10.5pt,step:12.6pt,font:cn,align-to:left,bold:false,lag:0pt,j:false)=if c!=[]{
    block(width:100%,above:lag,{
      set text(size:n,font:font,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:step - n,spacing:step - n,justify:j)
      align(align-to,c)
    })
  }
  let field(tag,c,en:false)=if c not in ([],none,""){
    row([#text(tag,font:if en{latin-serif}else{hei},weight:"bold",size:10.5pt)#c],n:if en{10.5pt}else{9pt},
      step:if en{15.75pt}else{13.5pt},font:if en{latin-serif}else{cn},j:true)
  }
  let credits(en:false)={
    let nk=if en{"name_en"}else{"name"}
    let authors=a.enumerate().map(((i,x))=>{
      let real=x.at(nk,default:"")
      let ns=if places.len()>1{affiliation(x).dedup().map(u=>str(places.position(q=>q==u)+1))}else{()}
      let mark=ns.join(",")+(if str(i+1) in resp{"*"}else{""})
      if real!=""{
        let nice=if not en and real.clusters().len()==2 and real.contains(regex("^[\p{Han}]{2}$")){real.clusters().join("　")}else{real}
        [#nice#if mark!=""{super(mark)}]
      }
    }).filter(x=>x!=none)
    if authors.len()>0{row(authors.join(if en{", "}else{"，"}),n:if en{10.5pt}else{12pt},step:if en{15.75pt}else{18pt},font:if en{latin-serif}else{zh-kai+latin-serif},align-to:center,lag:6pt)}
    let us=places.enumerate().map(((i,z))=>{
      let mapped=bands.find(x=>x.name==z)
      let val=if not en{z}else if mapped!=none{mapped.at("name_en",default:"")}else{
        a.map(x=>{let p=affiliation(x).position(q=>q==z)
          if p==none{""}else{x.at("affiliation_en",default:"").split(regex("[;；] *")).at(p,default:"")}}).find(x=>x!="")
      }
      if val not in (none,""){[#if places.len()>1{[#(i+1). ]}#val]}
    }).filter(x=>x!=none)
    if us.len()>0{row([( #us.join(if en{"; "}else{"； "}) )],n:if en{10.5pt}else{9pt},step:if en{15.75pt}else{13.5pt},
      font:if en{latin-serif}else{cn},align-to:center,lag:4pt)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(left:70.9pt,right:56.7pt,top:62.35pt,bottom:65pt),
    header:none,numbering:"1",number-align:left,footer-descent:4.9pt)
  set text(size:body-size,font:cn,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:pitch - body-size,spacing:pitch - body-size,justify:true)
  let notes=if b{()}else{
    (([基金项目：],get("funding")),([作者简介：],get("author_bio")),([\*通讯作者：],get("contact"))).filter(((_,c))=>c!="")
  }
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let title-note=if notes.len()>0{footnote(numbering:_=>[],notes.map(((k,v))=>[#k#v]).join(linebreak()))}
  row([#meta.title#title-note],n:22pt,step:33pt,align-to:center,bold:true)
  if get("subtitle")!=""{row([——#get("subtitle")],n:14pt,step:18pt,align-to:center,bold:true)}
  if notes.len()>0{counter(footnote).update(0)}
  credits()
  let abstract-frag(lang)={
    let ks=if lang=="zh"{("目的","方法","结果","结论")}else{("Objective","Methods","Results","Conclusion")}
    let res=ks.zip(("objective","method","result","conclusion")).map(((name,key))=>{let val=s("abstract-"+lang+"-"+key);if val!=[]{[(#name) #val]}}).filter(x=>x!=none)
    if res.len()==0{s(if lang=="zh"{"abstract"}else{"abstract-en"})}else{res.join([ ])}
  }
  v(6pt);field([摘　要：],abstract-frag("zh"))
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  if get("clc")!=""{row([中图分类号：#get("clc")],font:hei,bold:true)}
  if get("title_en")!=""{row(text(get("title_en"),font:latin-sans),n:12pt,step:18pt,align-to:center,bold:true,lag:6pt)}
  credits(en:true)
  field([Abstract: ],abstract-frag("en"),en:true)
  if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("；"),en:true)}
  v(6.3pt)
  let items=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let first-head=items.find(x=>x.func()==heading and x.depth==1)
  let intro=first-head!=none and first-head.body in ([引言],[前言],[绪论],[导言],[Introduction])
  let sec-number(..args)={
    let ns=args.pos();let top=ns.first() - if intro{1}else{0}
    if top==0 and ns.len()==1{[]}
    else if ns.len()>=4{numbering("（1）",ns.last())}
    else{numbering("1.1",top,..ns.slice(1))}
  }
  set heading(numbering:sec-number)
  show heading:t=>context{
    let n=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    if not (intro and t.depth==1 and n==[] and t.body==first-head.body){
      if t.depth==3{[#n#h(.6em)#t.body#h(2em)]}else{block(sticky:true,above:if t.depth==1{7pt}else{4pt},below:3pt,if t.depth < 3 {
        row([#if n!=[]{[#n#h(.6em)]}#t.body],n:if t.depth==1{12pt}else{10.5pt},step:15.6pt,font:hei)
      }else{row([#n#h(.6em)#t.body])})}
    }
  }
  let records(k)=get(k).split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and x.last()!="")
  let lookup(k,n)=records(k).find(x=>x.first()==n)
  let fig-no(f)=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:4pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt,font:cn)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set block(breakable:true)
  show figure.where(kind:image):f=>context{
    let extra=lookup("figure_notes",fig-no(f)); let notes=if extra!=none{row(extra.last(),n:9pt,step:12pt,align-to:center)}
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context {
          row([Fig. #fig-no(f)#h(.5em)#t.body],n:9pt,step:12pt,font:latin-serif,align-to:center)
        }
      }
      block(width:100%,breakable:true,{notes;c})
    }
    align(center,block(width:160mm,f))
  }
  show figure.where(kind:table):f=>{
    let body=if f.body.func()==[].func(){f.body.children}else{()}
    let paired=body.len()==2 and body.first().func()==table
    show block.where(above:.35em):x=>if not paired or x.body.func()==align{x}
    show figure.caption:c=>context{
      let n=fig-no(f)
      row([表#n#h(.5em)#c.body],n:9pt,step:12pt,align-to:center,bold:true)
    }
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let trans=table.cell(colspan:hd.children.len(),inset:0pt,context if paired and here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context row([Table #fig-no(f)#h(.5em)#it.body],n:9pt,step:12pt,font:latin-serif,align-to:center,bold:true)
          }
          body.last()
        })
        table(columns:t.columns,align:t.align,table.header(trans,table.hline(stroke:.8pt),..hd.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.8pt))
      }else{t}
    }
    align(center,block(width:160mm,breakable:true,f))
    context{
      let note=lookup("table_notes",fig-no(f))
      if note!=none{row(note.last(),n:7.5pt,step:10pt,lag:1pt)}
    }
  }
  set table(stroke:none,inset:(x:2.2pt,y:2.3pt),align:center)
  show table:set text(size:7.5pt,weight:"regular")
  show table:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show regex("[!-~]{48,}"):it=>it.text.clusters().chunks(12).map(x=>x.join("")).join(sym.zws)
  oni-run-in-headings(slots.body,levels:(3,))
  if not b and s("acknowledgements")!=[]{v(5pt);row([致谢],bold:true,font:hei);s("acknowledgements")}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if s("appendix")not in (none,[],[ ]){render-appendix(s("appendix"), bare:{v(6pt);row([附录],bold:true,font:hei)})}
  let bib=slots.at("bib_entries",default:())
  if slots.at("bibliography",default:none) not in (none,[]){
    v(7.8pt);block(sticky:true,row([参考文献：],bold:true));v(3pt)
    set text(size:9pt)
    {set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt);slots.at("bib_manual", default: none)}
    if bib.len()>0{oni-bib-default(entries:bib.map(e=>{
      let t=lookup("reference_translation",e.key)
      if e.lang=="zh" and t!=none{
        e.insert("body",[#e.body#linebreak()#text(t.last(),font:latin-serif)])
      }
      e
    }),leading:4.5pt,entry-spacing:4.5pt)}
  }
}
