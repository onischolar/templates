#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let mode=meta.at("document_part",default:"main")
  let title=meta.title
  let units(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let institutes=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if title==""{"Untitled manuscript"}else{title},author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:8pt)
  set heading(numbering:none)
  show heading:set text(font:latin-sans,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:4pt)
  show heading.where(level:3):set text(style:"italic",size:11pt)
  show heading.where(level:4):set text(style:"italic",size:11pt)
  show heading.where(level:5):set text(style:"italic",size:11pt)
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ | ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(justify:false,leading:4pt,first-line-indent:0pt)
  set table(inset:(x:2pt,y:3pt))
  show table:set text(size:10pt)
  let title-block()=if title!="" {block(width:100%,sticky:true,below:10pt,text(font:latin-sans,size:17pt,weight:"bold",title))}
  let identity(all:false)=if named{
    if all{
      for a in authors {
        strong(a.name)
        parbreak()
        for u in units(a){u;parbreak()}
        if a.at("email",default:"")!=""{link("mailto:"+a.email,a.email);parbreak()}
      }
    }else{
      if authors.len()>0{
        block(width:100%,sticky:true,authors.map(a=>{
          let nums=units(a).map(u=>str(institutes.position(x=>x==u)+1)).join(",")
          [#a.name#if nums!=""{super(nums)}#if a in contacts{super("*")}]
        }).join(", "))
        for (i,u) in institutes.enumerate(){block(width:100%,text(size:10pt,[#super(str(i+1)) #u]))}
      }
    }
    if has("present-addresses"){s("present-addresses")}
  }
  let part(k,name,level:1)=if has(k){
    let nodes=s(k).at("children",default:(s(k),))
    if not nodes.any(n=>n.func()==heading and n.depth==1){heading(level:level,name)}
    s(k)
  }
  let refs()={
    if has("bibliography"){heading[References];render-bib(slots.bibliography,size:10pt,leading:4pt,entry-spacing:3pt)}
    else if has("bib_manual"){heading[References];s("bib_manual")}
  }
  let appendix()=if has("appendix"){
    let ap=s("appendix")
    let nodes=ap.at("children",default:(ap,))
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:nodes.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:10pt,below:4pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading[Appendix]}
        nodes.slice(start,stop).join()
      }
    }
  }
  let supplementary()={
    heading[Supplementary Information]
    appendix()
    if has("supplementary-information"){s("supplementary-information")}
  }
  let cover()=if named{
    heading[Cover letter]
    title-block()
    identity(all:true)
    if has("cover-letter"){s("cover-letter")}
    part("related-manuscripts",[Related manuscripts])
    part("prior-editor-discussions",[Prior editorial discussions])
    part("reviewer-suggestions",[Reviewer suggestions])
  }else{[Turn off anonymity to export the confidential, named cover letter.]}
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{title-block();supplementary();refs();return}
  title-block()
  identity()
  part("abstract",[Abstract])
  let original=if has("body"){s("body")}else{[]}
  let groups=()
  let group=(head:none,items:())
  for node in original.at("children",default:(original,)){
    if node.func()==heading and node.depth==1{
      if group.head!=none or group.items.len()>0{groups.push(group)}
      group=(head:node,items:())
    }else{group.items.push(node)}
  }
  if group.head!=none or group.items.len()>0{groups.push(group)}
  let is-method(g)=g.head!=none and lower(g.head.body.at("text",default:"")) in ("methods","materials and methods","methodology")
  {
    show heading.where(level:1): h=>if lower(h.body.at("text",default:""))=="introduction"{[]}else{h}
    if has("introduction"){s("introduction")}
    for g in groups.filter(g=>not is-method(g)){
      if g.head!=none{g.head}
      g.items.join()
    }
  }
  let methods=groups.filter(is-method)
  if methods.len()>0 or has("methods") or has("ai-declaration") or has("ai-declaration-blind"){
    let method-nodes=if has("methods"){s("methods").at("children",default:(s("methods"),))}else{()}
    let has-method-head=method-nodes.any(n=>n.func()==heading and n.depth==1 and lower(n.body.at("text",default:""))=="methods")
    if methods.len()==0 and not has-method-head{heading[Methods]}
    for g in methods{g.head;g.items.join()}
    if has("methods"){
      for node in method-nodes{
        if methods.len()>0 and node.func()==heading and node.depth==1 and lower(node.body.at("text",default:""))=="methods"{
          show heading:h=>[]
          node
        }else{node}
      }
    }
    if named and has("ai-declaration"){part("ai-declaration",[AI use])}
    else if has("ai-declaration-blind"){part("ai-declaration-blind",[AI use])}
  }
  if named{part("data-availability",[Data availability],level:2);part("code-availability",[Code availability],level:2)}
  else{part("anonymous-data-availability",[Data availability],level:2);part("code-availability-blind",[Code availability],level:2)}
  refs()
  if named{
    part("acknowledgements",[Acknowledgements])
    part("funding",[Funding])
    part("author-contributions",[Author contributions])
    part("competing-interests",[Competing interests])
    part("additional-information",[Additional information])
    if has("correspondence"){part("correspondence",[Correspondence])}
    else if contacts.len()>0{
      heading[Correspondence]
      for a in contacts{a.name;if a.at("email",default:"")!=""{[, #link("mailto:"+a.email,a.email)]};parbreak()}
    }
  }else{part("competing-interests-blind",[Competing interests])}
  if has("extended-data"){
    heading[Extended Data]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    {
      show figure.where(kind:image):set figure(supplement:[Extended Data Fig.],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Extended Data Table],numbering:"1")
      s("extended-data")
    }
  }
  if has("appendix") or has("supplementary-information"){
    if mode=="complete"{pagebreak(weak:true);supplementary()}
    else{block(above:8pt,text(style:"italic",[The appendix and supplementary information are supplied separately. Choose Supplementary information in Export file.]))}
  }
  if named and ("cover-letter","related-manuscripts","prior-editor-discussions","reviewer-suggestions").any(has){
    if mode=="complete"{pagebreak(weak:true);cover()}
    else{block(above:8pt,text(style:"italic",[The confidential cover letter is supplied separately. Choose Cover letter in Export file.]))}
  }
}
